import 'package:flutter/material.dart';

import '../services/notif_service.dart';
import '../services/pengaturan_store.dart';
import '../theme/tema.dart';
import '../widgets/bar_navigasi.dart';
import '../widgets/kotak_judul.dart';
import 'belajar_screen.dart';
import 'capaian_screen.dart';
import 'hari_ini_screen.dart';
import 'jadwal_screen.dart';
import 'profil_screen.dart';

/// Kerangka layar setelah masuk: kotak judul di atas, isi di tengah, menu bawah.
/// Memuat pengaturan pengguna dulu (tema, gaya semangat, jam) sebelum menampilkan isi.
class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  int _indeks = 0;
  bool _siap = false;
  String? _galat;

  static const _judul = ['Hari Ini', 'Belajar', 'Jadwal', 'Capaian', 'Profil'];

  @override
  void initState() {
    super.initState();
    _mulai();
  }

  Future<void> _mulai() async {
    setState(() => _galat = null);
    try {
      await PengaturanStore.i.muat();
      if (!mounted) return;
      context.tema.ganti(PengaturanStore.i.nilai!.tema);
      setState(() => _siap = true);
      await NotifService.i.mulai();
      await NotifService.i.sinkron();
    } catch (_) {
      if (!mounted) return;
      setState(() => _galat =
          'Gagal memuat data. Pastikan skema database sudah dijalankan di Supabase dan internet aktif.');
    }
  }

  Widget _isi() {
    switch (_indeks) {
      case 0:
        return const HariIniScreen();
      case 1:
        return const BelajarScreen();
      case 2:
        return const JadwalScreen();
      case 3:
        return const CapaianScreen();
      default:
        return const ProfilScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_siap) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: _galat == null
                ? const CircularProgressIndicator()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_galat!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: context.palet.aksenTua,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      FilledButton(
                          onPressed: _mulai, child: const Text('Coba lagi')),
                    ],
                  ),
          ),
        ),
      );
    }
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
