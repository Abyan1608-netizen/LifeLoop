import 'package:flutter/material.dart';

enum TemaWarna { pinkHijau, biruMint }

/// Satu set warna aplikasi. Semua teks memakai [teks] atau [teksRedup];
/// kontrasnya diuji di test/palet_test.dart.
class Palet {
  const Palet({
    required this.nama,
    required this.latar,
    required this.kartu,
    required this.aksen,
    required this.aksen2,
    required this.teks,
    required this.teksRedup,
    required this.aksenTua,
    required this.hijauTua,
    required this.garis,
    required this.pemisah,
  });

  final String nama;
  final Color latar; // ivory: latar layar
  final Color kartu; // cream: kartu dan bilah navigasi
  final Color aksen; // pink soft: tombol utama, kotak judul
  final Color aksen2; // hijau soft: penanda berhasil
  final Color teks;
  final Color teksRedup;
  final Color aksenTua; // untuk teks atau ikon aksen di atas latar/kartu
  final Color hijauTua;
  final Color garis; // garis kolom isian dan tombol garis tepi
  final Color pemisah;

  static const pinkHijau = Palet(
    nama: 'Pink dan hijau',
    latar: Color(0xFFFFFDF6),
    kartu: Color(0xFFF8EFDC),
    aksen: Color(0xFFF6C6D0),
    aksen2: Color(0xFFBFDDC4),
    teks: Color(0xFF3B2F2F),
    teksRedup: Color(0xFF5A4848),
    aksenTua: Color(0xFFB5446E),
    hijauTua: Color(0xFF2F6B4A),
    garis: Color(0xFF8C7B6B),
    pemisah: Color(0xFFE3D2B5),
  );

  static const biruMint = Palet(
    nama: 'Biru dan mint',
    latar: Color(0xFFF8FBFE),
    kartu: Color(0xFFE8EFF6),
    aksen: Color(0xFFBBD6F2),
    aksen2: Color(0xFFC7E6D9),
    teks: Color(0xFF1F2A37),
    teksRedup: Color(0xFF475467),
    aksenTua: Color(0xFF1F4E8C),
    hijauTua: Color(0xFF2A6A5C),
    garis: Color(0xFF6B7A8C),
    pemisah: Color(0xFFD5DFEA),
  );

  static Palet dari(TemaWarna warna) =>
      warna == TemaWarna.pinkHijau ? pinkHijau : biruMint;
}
