import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'palet.dart';

/// Menyimpan tema warna yang sedang dipakai dan memberi tahu layar saat berganti.
class TemaController extends ChangeNotifier {
  TemaWarna _warna = TemaWarna.pinkHijau;

  TemaWarna get warna => _warna;
  Palet get palet => Palet.dari(_warna);

  void ganti(TemaWarna warna) {
    if (warna == _warna) return;
    _warna = warna;
    notifyListeners();
  }
}

/// Membagikan [TemaController] ke seluruh layar.
class TemaScope extends InheritedNotifier<TemaController> {
  const TemaScope({
    super.key,
    required TemaController controller,
    required super.child,
  }) : super(notifier: controller);

  static TemaController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TemaScope>();
    assert(scope != null, 'TemaScope tidak ditemukan di atas widget ini');
    return scope!.notifier!;
  }
}

extension PaletContext on BuildContext {
  Palet get palet => TemaScope.of(this).palet;
  TemaController get tema => TemaScope.of(this);
}

OutlineInputBorder _garis(Color warna) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: warna, width: 2),
    );

ThemeData buildTema(Palet p) {
  final dasar = ThemeData(useMaterial3: true, brightness: Brightness.light);
  final teksTema = GoogleFonts.nunitoTextTheme(dasar.textTheme)
      .apply(bodyColor: p.teks, displayColor: p.teks);
  final bentuk = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  final gayaTombol = GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w800);

  return dasar.copyWith(
    scaffoldBackgroundColor: p.latar,
    colorScheme: ColorScheme.light(
      primary: p.aksenTua,
      onPrimary: p.latar,
      secondary: p.hijauTua,
      onSecondary: p.latar,
      surface: p.latar,
      onSurface: p.teks,
      error: p.aksenTua,
    ),
    textTheme: teksTema,
    appBarTheme: AppBarTheme(
      backgroundColor: p.aksen,
      foregroundColor: p.teks,
      centerTitle: true,
      titleTextStyle: GoogleFonts.nunito(
          fontSize: 20, fontWeight: FontWeight.w800, color: p.teks),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.aksen,
        foregroundColor: p.teks,
        minimumSize: const Size.fromHeight(54),
        shape: bentuk,
        textStyle: gayaTombol,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.teks,
        minimumSize: const Size.fromHeight(54),
        shape: bentuk,
        side: BorderSide(color: p.garis, width: 2),
        textStyle: gayaTombol,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.aksenTua,
        minimumSize: const Size(48, 44),
        textStyle: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w800),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.kartu,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: _garis(p.garis),
      enabledBorder: _garis(p.garis),
      focusedBorder: _garis(p.aksenTua),
      errorBorder: _garis(p.aksenTua),
      focusedErrorBorder: _garis(p.aksenTua),
      hintStyle: GoogleFonts.nunito(color: p.teksRedup),
      errorStyle:
          GoogleFonts.nunito(color: p.aksenTua, fontWeight: FontWeight.w700),
    ),
  );
}
