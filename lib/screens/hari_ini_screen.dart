import 'package:flutter/material.dart';

import '../theme/tema.dart';

/// Layar Hari Ini. Untuk sekarang berisi contoh jadwal; data asli menyusul
/// setelah tabel rencana dan realisasi di Supabase dibuat.
class HariIniScreen extends StatelessWidget {
  const HariIniScreen({super.key});

  static const _contoh = <(String, String, bool)>[
    ('05:00', 'Bangun dan salat subuh', true),
    ('07:00', 'Belajar: Basis Data', true),
    ('13:00', 'Kerja', false),
    ('20:00', 'Ulas kartu hafalan', false),
    ('22:30', 'Tidur', false),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Jadwal hari ini',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text('Contoh tampilan; data aslimu menyusul.',
            style: TextStyle(color: p.teksRedup)),
        const SizedBox(height: 12),
        for (final (jam, nama, selesai) in _contoh)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.kartu,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.pemisah, width: 2),
            ),
            child: Row(
              children: [
                Text(jam,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(nama,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                ),
                Icon(
                  selesai
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked,
                  color: selesai ? p.hijauTua : p.teksRedup,
                  semanticLabel: selesai ? 'Berhasil' : 'Belum',
                ),
              ],
            ),
          ),
      ],
    );
  }
}
