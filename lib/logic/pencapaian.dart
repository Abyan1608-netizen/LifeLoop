import '../models/model.dart';
import '../services/data_service.dart';
import 'lencana.dart';

class HasilPeriksa {
  const HasilPeriksa({required this.lencanaBaru, required this.hariSempurna});
  final List<String> lencanaBaru;
  final bool hariSempurna;
}

/// Memeriksa capaian setelah ada kegiatan berhasil atau sesi fokus selesai,
/// lalu menyimpan lencana yang baru diraih.
Future<HasilPeriksa> periksaPencapaian() async {
  final db = DataService.i;
  final h = hariIni();
  final rentang = await db.rencanaRentang(
    tgl(h.subtract(const Duration(days: 40))),
    tgl(h),
  );
  final hariIniList = rentang.where((r) => r.tanggal == tgl(h)).toList();
  final sempurna = hariIniList.isNotEmpty &&
      hariIniList.every((r) => r.status == Status.berhasil);
  final streak = hitungStreak(rentang, h);
  final totalFokus = await db.jumlahSesiFokus();
  final fokusHariIni = await db.jumlahSesiFokus(sejak: h);

  final layak = <String>{};
  if (rentang.any((r) => r.status == Status.berhasil)) {
    layak.add('langkah_pertama');
  }
  if (sempurna && hariIniList.length >= 3) layak.add('hari_sempurna');
  if (streak >= 3) layak.add('streak_3');
  if (streak >= 7) layak.add('streak_7');
  if (streak >= 30) layak.add('streak_30');
  if (totalFokus >= 1) layak.add('fokus_pertama');
  if (fokusHariIni >= 4) layak.add('fokus_empat');

  final sudah = (await db.daftarLencana()).toSet();
  final baru = layak.difference(sudah).toList();
  for (final k in baru) {
    await db.berikanLencana(k);
  }
  return HasilPeriksa(lencanaBaru: baru, hariSempurna: sempurna);
}
