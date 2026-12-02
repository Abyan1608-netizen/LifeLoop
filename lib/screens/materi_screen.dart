import 'package:flutter/material.dart';

import '../models/model.dart';
import '../services/data_service.dart';
import '../theme/tema.dart';
import 'ulas_screen.dart';

/// Satu materi: isi, ringkasan AI, dan kartu hafalan.
class MateriScreen extends StatefulWidget {
  const MateriScreen({super.key, required this.materi});

  final Materi materi;

  @override
  State<MateriScreen> createState() => _MateriScreenState();
}

class _MateriScreenState extends State<MateriScreen> {
  late Materi _m = widget.materi;
  int _jumlahKartu = 0;
  bool _sibuk = false;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muatKartu();
  }

  Future<void> _muatKartu() async {
    try {
      final n = await DataService.i.jumlahKartuMateri(_m.id);
      if (mounted) setState(() => _jumlahKartu = n);
    } catch (_) {}
  }

  static const _galatAi =
      'AI belum bisa dihubungi. Pastikan fungsi "ringkas" sudah dipasang di Supabase.';

  Future<void> _ringkas() async {
    setState(() {
      _sibuk = true;
      _galat = null;
    });
    try {
      final r = await DataService.i.ai('ringkasan', _m.isi);
      final teks = (r['ringkasan'] ?? '').toString().trim();
      if (teks.isEmpty) throw Exception('kosong');
      await DataService.i.simpanRingkasan(_m.id, teks);
      if (!mounted) return;
      setState(() {
        _m = _m.denganRingkasan(teks);
        _sibuk = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sibuk = false;
        _galat = _galatAi;
      });
    }
  }

  Future<void> _buatKartu() async {
    setState(() {
      _sibuk = true;
      _galat = null;
    });
    try {
      final r = await DataService.i.ai('kartu', _m.isi);
      final daftar = (r['kartu'] as List? ?? [])
          .whereType<Map>()
          .map((k) => Map<String, dynamic>.from(k))
          .where((k) =>
              (k['depan'] ?? '').toString().isNotEmpty &&
              (k['belakang'] ?? '').toString().isNotEmpty)
          .toList();
      if (daftar.isEmpty) throw Exception('kosong');
      await DataService.i.tambahKartu(_m.id, daftar);
      await _muatKartu();
      if (!mounted) return;
      setState(() => _sibuk = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${daftar.length} kartu hafalan dibuat.')));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sibuk = false;
        _galat = _galatAi;
      });
    }
  }

  Future<void> _hapus() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus materi?'),
        content: const Text('Ringkasan dan semua kartunya ikut terhapus.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ya != true) return;
    try {
      await DataService.i.hapusMateri(_m.id);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) setState(() => _galat = 'Gagal menghapus materi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Scaffold(
      appBar: AppBar(
        title: Text(_m.judul, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Hapus materi',
            onPressed: _hapus,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _sibuk ? null : _ringkas,
                    child: Text(_m.ringkasan == null ? 'Ringkas' : 'Ringkas ulang'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _sibuk ? null : _buatKartu,
                    child: const Text('Buat kartu'),
                  ),
                ),
              ],
            ),
            if (_sibuk)
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_galat != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_galat!,
                    style: TextStyle(
                        color: p.aksenTua, fontWeight: FontWeight.w800)),
              ),
            if (_jumlahKartu > 0) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => UlasScreen(materiId: _m.id))),
                icon: const Icon(Icons.style_outlined),
                label: Text('Ulas kartu materi ini ($_jumlahKartu kartu)'),
              ),
            ],
            if (_m.ringkasan != null) ...[
              const SizedBox(height: 16),
              const Text('Ringkasan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: p.aksen2,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SelectableText(_m.ringkasan!,
                    style: const TextStyle(fontSize: 15, height: 1.5)),
              ),
            ],
            const SizedBox(height: 16),
            const Text('Materi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.kartu,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.pemisah, width: 2),
              ),
              child: SelectableText(_m.isi,
                  style: const TextStyle(fontSize: 15, height: 1.5)),
            ),
          ],
        ),
      ),
    );
  }
}
