import 'package:flutter/material.dart';

import '../widgets/bar_navigasi.dart';
import '../widgets/kotak_judul.dart';
import 'hari_ini_screen.dart';
import 'profil_screen.dart';
import 'tab_menyusul.dart';

/// Kerangka layar setelah masuk: kotak judul di atas, isi di tengah, menu bawah.
class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  int _indeks = 0;

  static const _judul = ['Hari Ini', 'Belajar', 'Jadwal', 'Capaian', 'Profil'];

  Widget _isi() {
    switch (_indeks) {
      case 0:
        return const HariIniScreen();
      case 1:
        return const TabMenyusul(
          ikon: Icons.menu_book_outlined,
          pesan: 'Belajar dengan AI: ringkasan, kartu hafalan, dan kuis.',
        );
      case 2:
        return const TabMenyusul(
          ikon: Icons.calendar_month_outlined,
          pesan: 'Jadwal hidup dari bangun sampai tidur.',
        );
      case 3:
        return const TabMenyusul(
          ikon: Icons.check_circle_outline,
          pesan: 'Capaian: apa yang berhasil dan belum berhasil.',
        );
      default:
        return const ProfilScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          KotakJudul(judul: _judul[_indeks]),
          Expanded(child: _isi()),
        ],
      ),
      bottomNavigationBar: BarNavigasi(
        indeks: _indeks,
        onPilih: (i) => setState(() => _indeks = i),
      ),
    );
  }
}
