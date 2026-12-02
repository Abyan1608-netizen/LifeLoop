import 'package:flutter/material.dart';

import '../theme/tema.dart';

/// Menu bawah. Menu yang sedang dipilih hanya menampilkan ikonnya;
/// menu lain menampilkan ikon dan tulisan.
class BarNavigasi extends StatelessWidget {
  const BarNavigasi({super.key, required this.indeks, required this.onPilih});

  final int indeks;
  final ValueChanged<int> onPilih;

  static const _menu = <(IconData, String)>[
    (Icons.home_outlined, 'Hari Ini'),
    (Icons.menu_book_outlined, 'Belajar'),
    (Icons.calendar_month_outlined, 'Jadwal'),
    (Icons.check_circle_outline, 'Capaian'),
    (Icons.person_outline, 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Material(
      color: p.kartu,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
          child: Row(
            children: [
              for (var i = 0; i < _menu.length; i++)
                Expanded(
                  child: _Butir(
                    ikon: _menu[i].$1,
                    nama: _menu[i].$2,
                    terpilih: i == indeks,
                    onTap: () => onPilih(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Butir extends StatelessWidget {
  const _Butir({
    required this.ikon,
    required this.nama,
    required this.terpilih,
    required this.onTap,
  });

  final IconData ikon;
  final String nama;
  final bool terpilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Semantics(
      button: true,
      selected: terpilih,
      label: nama,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
          color: terpilih ? p.aksen : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: SizedBox(
              height: 56,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    ikon,
                    size: terpilih ? 26 : 22,
                    color: terpilih ? p.teks : p.teksRedup,
                  ),
                  if (!terpilih)
                    Text(
                      nama,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: p.teksRedup,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
