import 'package:flutter/material.dart';

import '../theme/tema.dart';

/// Isi sementara untuk menu yang belum dibuat.
class TabMenyusul extends StatelessWidget {
  const TabMenyusul({super.key, required this.ikon, required this.pesan});

  final IconData ikon;
  final String pesan;

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 56, color: p.aksenTua),
            const SizedBox(height: 12),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text('Segera hadir.', style: TextStyle(color: p.teksRedup)),
          ],
        ),
      ),
    );
  }
}
