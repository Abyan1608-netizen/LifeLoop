import 'package:flutter/material.dart';

import '../rute.dart';
import '../services/auth_service.dart';
import '../theme/palet.dart';
import '../theme/tema.dart';

/// Profil: semua pengaturan. Sekarang baru pilihan warna dan Keluar;
/// kelompok lain (jadwal, Pomodoro, gaya semangat, pengingat) menyusul.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final tema = context.tema;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Tampilan',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('Warna aplikasi', style: TextStyle(color: p.teksRedup)),
        const SizedBox(height: 12),
        for (final w in TemaWarna.values)
          _PilihanWarna(
            palet: Palet.dari(w),
            dipilih: tema.warna == w,
            onTap: () => tema.ganti(w),
          ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () async {
            await AuthService.instance.keluar();
            if (!context.mounted) return;
            Navigator.of(context)
                .pushNamedAndRemoveUntil(Rute.masuk, (_) => false);
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Keluar'),
        ),
      ],
    );
  }
}

class _PilihanWarna extends StatelessWidget {
  const _PilihanWarna({
    required this.palet,
    required this.dipilih,
    required this.onTap,
  });

  final Palet palet;
  final bool dipilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Semantics(
      button: true,
      selected: dipilih,
      label: palet.nama,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: p.kartu,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: dipilih ? p.aksenTua : p.pemisah,
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                _Bulat(palet.aksen),
                const SizedBox(width: 6),
                _Bulat(palet.aksen2),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    palet.nama,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
                if (dipilih) Icon(Icons.check_circle_rounded, color: p.aksenTua),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Bulat extends StatelessWidget {
  const _Bulat(this.warna);
  final Color warna;

  @override
  Widget build(BuildContext context) => Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: warna,
          shape: BoxShape.circle,
          border: Border.all(color: context.palet.garis, width: 1.5),
        ),
      );
}
