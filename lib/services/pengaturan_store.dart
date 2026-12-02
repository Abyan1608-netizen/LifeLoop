import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/model.dart';
import 'data_service.dart';
import 'notif_service.dart';

/// Pengaturan pengguna yang sedang masuk. Setiap perubahan disimpan ke Supabase
/// dan pengingat dijadwalkan ulang.
class PengaturanStore extends ChangeNotifier {
  PengaturanStore._();
  static final PengaturanStore i = PengaturanStore._();

  Pengaturan? nilai;

  Future<void> muat() async {
    final u = Supabase.instance.client.auth.currentUser;
    final dariDaftar = u?.userMetadata?['nama'];
    final nama = dariDaftar is String && dariDaftar.isNotEmpty
        ? dariDaftar
        : (u?.email?.split('@').first ?? '');
    nilai = await DataService.i.muatPengaturan(nama);
    notifyListeners();
  }

  Future<void> ubah(Pengaturan baru) async {
    nilai = baru;
    notifyListeners();
    try {
      await DataService.i.simpanPengaturan(baru);
    } catch (_) {
      // Perubahan tetap berlaku di layar; tersimpan lagi pada perubahan berikutnya.
    }
    NotifService.i.sinkron();
  }

  void bersihkan() {
    nilai = null;
  }
}
