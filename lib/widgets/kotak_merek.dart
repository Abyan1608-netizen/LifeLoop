import 'package:flutter/material.dart';

import '../theme/tema.dart';

/// Kotak berwarna di bagian atas layar Masuk dan Daftar: logo, nama, dan tagline.
class KotakMerek extends StatelessWidget {
  const KotakMerek({
    super.key,
    required this.judul,
    required this.subjudul,
    this.warna,
    this.ukuranLogo = 64,
    this.ukuranJudul = 32,
  });

  final String judul;
  final String subjudul;
  final Color? warna;
  final double ukuranLogo;
  final double ukuranJudul;

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        24,
        MediaQuery.of(context).padding.top + 24,
        24,
        32,
      ),
      decoration: BoxDecoration(
        color: warna ?? p.aksen,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: ukuranLogo,
            height: ukuranLogo,
            decoration: BoxDecoration(color: p.latar, shape: BoxShape.circle),
            child: Icon(
              Icons.published_with_changes_rounded,
              size: ukuranLogo / 2,
              color: p.teks,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            judul,
            style: TextStyle(fontSize: ukuranJudul, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            subjudul,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
