import 'package:supabase_flutter/supabase_flutter.dart';

class HasilDaftar {
  const HasilDaftar({this.galat, this.perluKonfirmasi = false});
  final String? galat;

  /// True bila Supabase meminta akun dikonfirmasi lewat email dulu.
  final bool perluKonfirmasi;
}

/// Masuk, daftar, dan keluar lewat Supabase.
///
/// Kunci diberikan saat menjalankan aplikasi, tidak disimpan di kode:
///   flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _url = String.fromEnvironment('SUPABASE_URL');
  static const _kunci = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const alamatKembali = 'io.supabase.lifeloop://login-callback/';

  static bool get terhubung => _url.isNotEmpty && _kunci.isNotEmpty;

  SupabaseClient get _db => Supabase.instance.client;

  Future<void> mulai() async {
    await Supabase.initialize(url: _url, anonKey: _kunci);
  }

  bool get sudahMasuk => _db.auth.currentSession != null;

  Stream<AuthState> get perubahan => _db.auth.onAuthStateChange;

  /// Mengembalikan pesan galat, atau null bila berhasil.
  Future<String?> masuk(String email, String sandi) async {
    try {
      await _db.auth.signInWithPassword(email: email, password: sandi);
      return null;
    } on AuthException catch (e) {
      return _terjemah(e.message);
    } catch (_) {
      return 'Tidak bisa terhubung. Periksa koneksi internet.';
    }
  }

  Future<HasilDaftar> daftar(String nama, String email, String sandi) async {
    try {
      final r = await _db.auth
          .signUp(email: email, password: sandi, data: {'nama': nama});
      return HasilDaftar(perluKonfirmasi: r.session == null);
    } on AuthException catch (e) {
      return HasilDaftar(galat: _terjemah(e.message));
    } catch (_) {
      return const HasilDaftar(
          galat: 'Tidak bisa terhubung. Periksa koneksi internet.');
    }
  }

  /// Membuka halaman Google di browser. Hasilnya diterima lewat [perubahan].
  Future<String?> masukDenganGoogle() async {
    try {
      await _db.auth
          .signInWithOAuth(OAuthProvider.google, redirectTo: alamatKembali);
      return null;
    } on AuthException catch (e) {
      return _terjemah(e.message);
    } catch (_) {
      return 'Masuk dengan Google belum bisa dipakai.';
    }
  }

  Future<void> keluar() => _db.auth.signOut();

  String _terjemah(String pesan) {
    final p = pesan.toLowerCase();
    if (p.contains('invalid login')) return 'Email atau kata sandi salah.';
    if (p.contains('already registered')) return 'Email ini sudah terdaftar.';
    if (p.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Buka email dari kami dulu.';
    }
    if (p.contains('password')) return 'Kata sandi belum memenuhi syarat.';
    return pesan;
  }
}
