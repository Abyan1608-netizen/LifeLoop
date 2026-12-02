import 'dart:math';

import 'package:flutter/material.dart';

import '../models/model.dart';
import '../services/data_service.dart';
import '../theme/tema.dart';

/// Mengulas kartu yang jatuh tempo. "Ingat" menggandakan jarak ulasan
/// (1, 2, 4, 8 ... hari, paling lama 60); "Lupa" mengulang besok dan
/// menaruh kartu di akhir antrean hari ini.
class UlasScreen extends StatefulWidget {
  const UlasScreen({super.key, this.materiId});

  final String? materiId;

  @override
  State<UlasScreen> createState() => _UlasScreenState();
}

class _UlasScreenState extends State<UlasScreen> {
  List<Kartu>? _antrean;
  bool _terbuka = false;
  int _diulas = 0;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final k = await DataService.i.kartuJatuhTempo(materiId: widget.materiId);
      if (!mounted) return;
      setState(() => _antrean = k);
    } catch (_) {
      if (!mounted) return;
      setState(() => _galat = 'Gagal memuat kartu. Periksa koneksi internet.');
    }
  }

  Future<void> _nilai(bool ingat) async {
    final antrean = _antrean!;
    final k = antrean.first;
    final interval = ingat ? max(1, min(60, k.interval * 2)) : 1;
    final tempo = hariIni().add(Duration(days: interval));
    try {
      await DataService.i.nilaiKartu(k, interval, tempo);
    } catch (_) {
      if (mounted) setState(() => _galat = 'Gagal menyimpan penilaian.');
      return;
    }
    if (!mounted) return;
    setState(() {
      _galat = null;
      _terbuka = false;
      final sisa = antrean.sublist(1);
      if (ingat) {
        _diulas++;
        _antrean = sisa;
      } else {
        _antrean = [...sisa, k];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final antrean = _antrean;

    Widget isi;
    if (_galat != null && antrean == null) {
      isi = Center(
          child: Text(_galat!,
              style: TextStyle(color: p.aksenTua, fontWeight: FontWeight.w800)));
    } else if (antrean == null) {
      isi = const Center(child: CircularProgressIndicator());
    } else if (antrean.isEmpty) {
      isi = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_rounded, size: 64, color: p.hijauTua),
            const SizedBox(height: 12),
            Text(
              _diulas == 0 ? 'Tidak ada kartu untuk diulas.' : 'Selesai! $_diulas kartu diulas.',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Kembali'),
            ),
          ],
        ),
      );
    } else {
      final k = antrean.first;
      isi = Column(
        children: [
          Text('Sisa ${antrean.length} kartu',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: p.teksRedup)),
          const SizedBox(height: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _terbuka = true),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _terbuka ? p.aksen2 : p.kartu,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: p.pemisah, width: 2),
                ),
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(k.depan,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w800)),
                        if (_terbuka) ...[
                          const SizedBox(height: 20),
                          Divider(color: p.garis, thickness: 2),
                          const SizedBox(height: 20),
                          Text(k.belakang,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700)),
                        ] else ...[
                          const SizedBox(height: 20),
                          Text('Ketuk untuk melihat jawaban',
                              style: TextStyle(
                                  fontSize: 14, color: p.teksRedup)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_galat != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_galat!,
                  style:
                      TextStyle(color: p.aksenTua, fontWeight: FontWeight.w800)),
            ),
          const SizedBox(height: 16),
          if (!_terbuka)
            FilledButton(
              onPressed: () => setState(() => _terbuka = true),
              child: const Text('Tampilkan jawaban'),
            )
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _nilai(false),
                    child: const Text('Lupa'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _nilai(true),
                    child: const Text('Ingat'),
                  ),
                ),
              ],
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Ulas kartu')),
      body: SafeArea(
        child: Padding(padding: const EdgeInsets.all(20), child: isi),
      ),
    );
  }
}
