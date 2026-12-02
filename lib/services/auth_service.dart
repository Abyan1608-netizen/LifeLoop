import 'package:supabase_flutter/supabase_flutter.dart';

/// Masuk, daftar, dan keluar.
///
/// Kunci Supabase diberikan saat menjalankan aplikasi, tidak disimpan di kode:
///   flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
/// Tanpa kunci, aplikasi berjalan dalam mode demo (semua login dianggap berhasil)
/// supaya tampilan bisa dicoba dulu.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _url = String.fromEnvironment('SUPABASE_URL');
  static const _kunci = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get terhubung => _url.isNotEmpty && _kunci.isNotEmpty;

  bool _demoMasuk = false;

  Future<void> mulai() async {
    if (terhubung) {
      await Supabase.initialize(url: _url, anonKey: _kunci);
    }
  }

  bool get sudahMasuk => terhubung
      ? Supabase.instance.client.auth.currentSession != null
      : _demoMasuk;

  /// Mengembalikan pesan galat, atau null bila berhasil.
  Future<String?> masuk(String email, String sandi) async {
    if (!terhubung) {
      _demoMasuk = true;
      return null;
    }
    try {
      await Supabase.instance.client.auth
          .signInWithPassword(email: email, password: sandi);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Tidak bisa terhubung. Periksa koneksi internet.';
    }
  }

  Future<String?> daftar(String nama, String email, String sandi) async {
    if (!terhubung) {
      _demoMasuk = true;
      return null;
    }
    try {
      await Supabase.instance.client.auth
          .signUp(email: email, password: sandi, data: {'nama': nama});
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Tidak bisa terhubung. Periksa koneksi internet.';
    }
  }

  Future<String?> masukDenganGoogle() async {
    if (!terhubung) {
      _demoMasuk = true;
      return null;
    }
    try {
      await Supabase.instance.client.auth.signInWithOAuth(OAuthProvider.google);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Masuk dengan Google belum bisa dipakai.';
    }
  }

  Future<void> keluar() async {
    if (!terhubung) {
      _demoMasuk = false;
      return;
    }
    await Supabase.instance.client.auth.signOut();
  }
}
