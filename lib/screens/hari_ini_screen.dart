import 'package:flutter/material.dart';

import '../logic/pesan.dart';
import '../models/model.dart';
import '../services/pengaturan_store.dart';
import '../theme/tema.dart';
import '../widgets/daftar_rencana.dart';
import 'pomodoro_screen.dart';

/// Hari Ini: pesan semangat, tombol fokus, dan jadwal hari ini.
class HariIniScreen extends StatelessWidget {
  const HariIniScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final pengaturan = PengaturanStore.i.nilai!;
    final jam = DateTime.now().hour;
    final situasi = jam < 11
        ? Situasi.pagi
        : jam >= 21
            ? Situasi.cekMalam
            : Situasi.siang;

    return DaftarRencana(
      hari: hariIni(),
      header: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.aksen2,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            buatPesan(pengaturan, situasi),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PomodoroScreen()),
          ),
          icon: const Icon(Icons.timer_outlined),
          label: Text('Mulai fokus ${pengaturan.fokus} menit'),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
