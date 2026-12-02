import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeloop/theme/palet.dart';

double _kontras(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final terang = la > lb ? la : lb;
  final gelap = la > lb ? lb : la;
  return (terang + 0.05) / (gelap + 0.05);
}

void main() {
  for (final w in TemaWarna.values) {
    final p = Palet.dari(w);
    group('kontras ${p.nama}', () {
      test('teks di atas latar, kartu, dan aksen minimal 4.5', () {
        expect(_kontras(p.teks, p.latar), greaterThanOrEqualTo(4.5));
        expect(_kontras(p.teks, p.kartu), greaterThanOrEqualTo(4.5));
        expect(_kontras(p.teks, p.aksen), greaterThanOrEqualTo(4.5));
        expect(_kontras(p.teks, p.aksen2), greaterThanOrEqualTo(4.5));
      });
      test('teks redup di atas latar, kartu, dan aksen minimal 4.5', () {
        expect(_kontras(p.teksRedup, p.latar), greaterThanOrEqualTo(4.5));
        expect(_kontras(p.teksRedup, p.kartu), greaterThanOrEqualTo(4.5));
        expect(_kontras(p.teksRedup, p.aksen), greaterThanOrEqualTo(4.5));
      });
      test('warna tua di atas latar dan kartu minimal 4.5', () {
        expect(_kontras(p.aksenTua, p.latar), greaterThanOrEqualTo(4.5));
        expect(_kontras(p.aksenTua, p.kartu), greaterThanOrEqualTo(4.5));
        expect(_kontras(p.hijauTua, p.kartu), greaterThanOrEqualTo(4.5));
      });
    });
  }
}
