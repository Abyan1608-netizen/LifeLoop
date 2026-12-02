import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../logic/pesan.dart';
import '../models/model.dart';
import 'data_service.dart';
import 'pengaturan_store.dart';

/// Pengingat lokal di HP (tanpa Firebase). Setiap kali aplikasi dibuka atau
/// jadwal berubah, pengingat 7 hari ke depan dijadwalkan ulang.
class NotifService {
  NotifService._();
  static final NotifService i = NotifService._();

  static const idSelesaiFokus = 9001;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _siap = false;

  static const _detail = NotificationDetails(
    android: AndroidNotificationDetails(
      'lifeloop_pengingat',
      'Pengingat',
      channelDescription: 'Pengingat jadwal dan pesan semangat',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> mulai() async {
    try {
      tzdata.initializeTimeZones();
      const init = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _plugin.initialize(init);
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _siap = true;
    } catch (_) {
      _siap = false;
    }
  }

  Future<void> _jadwal(int id, String judul, String isi, DateTime waktu) async {
    if (!waktu.isAfter(DateTime.now())) return;
    await _plugin.zonedSchedule(
      id,
      judul,
      isi,
      tz.TZDateTime.from(waktu, tz.local),
      _detail,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> jadwalkanSelesaiFokus(
      DateTime waktu, String judul, String isi) async {
    if (!_siap) return;
    try {
      await _jadwal(idSelesaiFokus, judul, isi, waktu);
    } catch (_) {}
  }

  Future<void> batalkan(int id) async {
    if (!_siap) return;
    try {
      await _plugin.cancel(id);
    } catch (_) {}
  }

  Future<void> batalSemua() async {
    if (!_siap) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  /// Menjadwalkan ulang semua pengingat sesuai pengaturan dan jadwal terbaru.
  Future<void> sinkron() async {
    if (!_siap) return;
    try {
      await _plugin.cancelAll();
      final p = PengaturanStore.i.nilai;
      if (p == null || !p.pengingat) return;

      final hari = hariIni();
      for (var d = 0; d < 7; d++) {
        final h = hari.add(Duration(days: d));
        await _jadwal(1000 + d, 'Selamat pagi',
            buatPesan(p, Situasi.pagi), gabung(h, p.bangun));
        await _jadwal(2000 + d, 'Cek capaian hari ini',
            buatPesan(p, Situasi.cekMalam), gabung(h, p.cekMalam));
        await _jadwal(3000 + d, 'Waktunya tidur',
            buatPesan(p, Situasi.tidur), gabung(h, p.tidur));
      }

      final rencana = await DataService.i
          .rencanaRentang(tgl(hari), tgl(hari.add(const Duration(days: 6))));
      var n = 0;
      for (final r in rencana) {
        if (r.status != Status.belum) continue;
        final waktu = gabung(parseTgl(r.tanggal), r.jam)
            .subtract(const Duration(minutes: 10));
        await _jadwal(10000 + n, r.judul, 'Mulai pukul ${r.jam}. Siap-siap ya.',
            waktu);
        n++;
        if (n >= 50) break;
      }
    } catch (_) {
      // Pengingat bersifat tambahan; kegagalan tidak boleh mengganggu aplikasi.
    }
  }
}
