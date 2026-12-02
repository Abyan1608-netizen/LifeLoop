import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../logic/lencana.dart';
import '../models/model.dart';
import '../services/data_service.dart';
import '../theme/tema.dart';
import '../widgets/status_ui.dart';

/// Capaian: apa yang berhasil dan belum dalam 7 hari terakhir, streak, dan lencana.
class CapaianScreen extends StatefulWidget {
  const CapaianScreen({super.key});

  @override
  State<CapaianScreen> createState() => _CapaianScreenState();
}

class _CapaianScreenState extends State<CapaianScreen> {
  static final _hariPendek = DateFormat('E', 'id_ID');
  static final _tanggal = DateFormat('d MMM', 'id_ID');

  List<Rencana>? _rencana; // 40 hari terakhir
  Set<String> _lencana = {};
  int _fokusHariIni = 0;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final h = hariIni();
      final r = await DataService.i.rencanaRentang(
          tgl(h.subtract(const Duration(days: 40))), tgl(h));
      final l = await DataService.i.daftarLencana();
      final f = await DataService.i.jumlahSesiFokus(sejak: h);
      if (!mounted) return;
      setState(() {
        _rencana = r;
        _lencana = l.toSet();
        _fokusHariIni = f;
        _galat = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _galat = 'Gagal memuat capaian. Periksa koneksi internet.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final semua = _rencana;

    if (_galat != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_galat!,
                style:
                    TextStyle(color: p.aksenTua, fontWeight: FontWeight.w800)),
            TextButton(onPressed: _muat, child: const Text('Coba lagi')),
          ],
        ),
      );
    }
    if (semua == null) return const Center(child: CircularProgressIndicator());

    final h = hariIni();
    final tujuhHari = [
      for (var i = 6; i >= 0; i--) h.subtract(Duration(days: i))
    ];
    final mingguIni = semua
        .where((r) => !parseTgl(r.tanggal).isBefore(tujuhHari.first))
        .toList();
    int hitung(Status s) => mingguIni.where((r) => r.status == s).length;
    final streak = hitungStreak(semua, h);

    double nilaiHari(DateTime d) {
      final l = mingguIni.where((r) => r.tanggal == tgl(d)).toList();
      if (l.isEmpty) return 0;
      final n = l.fold<double>(
          0,
          (a, r) =>
              a +
              (r.status == Status.berhasil
                  ? 1
                  : r.status == Status.sebagian
                      ? 0.5
                      : 0));
      return n / l.length;
    }

    final perhatian = mingguIni
        .where((r) =>
            (r.status == Status.belum || r.status == Status.dilewati) &&
            parseTgl(r.tanggal).isBefore(h))
        .toList()
        .reversed
        .take(8)
        .toList();

    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: _Angka(
                    ikon: Icons.local_fire_department_rounded,
                    nilai: '$streak',
                    label: 'hari beruntun'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Angka(
                    ikon: Icons.timer_rounded,
                    nilai: '$_fokusHariIni',
                    label: 'sesi fokus hari ini'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('7 hari terakhir',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
            decoration: BoxDecoration(
              color: p.kartu,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.pemisah, width: 2),
            ),
            child: SizedBox(
              height: 130,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final d in tujuhHari)
                    Expanded(
                      child: Semantics(
                        label:
                            '${_hariPendek.format(d)}: ${(nilaiHari(d) * 100).round()} persen',
                        excludeSemantics: true,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: 8 + nilaiHari(d) * 80,
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                color: nilaiHari(d) >= 0.5
                                    ? p.hijauTua
                                    : p.aksenTua,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(_hariPendek.format(d),
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in Status.values)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: warnaStatus(p, s),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.pemisah, width: 2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(ikonStatus(s), size: 18, color: p.teks),
                      const SizedBox(width: 6),
                      Text('${s.label} ${hitung(s)}',
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Belum berhasil',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (perhatian.isEmpty)
            Text('Tidak ada yang tertinggal. Bagus!',
                style: TextStyle(fontSize: 15, color: p.teksRedup))
          else
            for (final r in perhatian)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(ikonStatus(r.status), color: p.aksenTua),
                title: Text(r.judul,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                    '${_tanggal.format(parseTgl(r.tanggal))} · ${r.status.label}',
                    style: TextStyle(color: p.teksRedup)),
              ),
          const SizedBox(height: 24),
          const Text('Lencana',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final e in semuaLencana.entries)
                _KotakLencana(
                  lencana: e.value,
                  diraih: _lencana.contains(e.key),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Angka extends StatelessWidget {
  const _Angka({required this.ikon, required this.nilai, required this.label});

  final IconData ikon;
  final String nilai;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.aksen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(ikon, size: 30, color: p.teks),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nilai,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w800)),
                Text(label,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KotakLencana extends StatelessWidget {
  const _KotakLencana({required this.lencana, required this.diraih});

  final Lencana lencana;
  final bool diraih;

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Semantics(
      label:
          '${lencana.nama}, ${diraih ? 'sudah diraih' : 'belum diraih'}. ${lencana.syarat}',
      excludeSemantics: true,
      child: Container(
        width: 104,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: diraih ? p.aksen2 : p.kartu,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.pemisah, width: 2),
        ),
        child: Column(
          children: [
            Icon(diraih ? lencana.ikon : Icons.lock_outline_rounded,
                size: 28, color: diraih ? p.hijauTua : p.teksRedup),
            const SizedBox(height: 6),
            Text(lencana.nama,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}
