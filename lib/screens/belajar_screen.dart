import 'package:flutter/material.dart';

import '../models/model.dart';
import '../services/data_service.dart';
import '../theme/tema.dart';
import 'materi_baru_screen.dart';
import 'materi_screen.dart';
import 'ulas_screen.dart';

/// Belajar: daftar materi, ringkasan dan kartu hafalan dengan AI, dan ulasan harian.
class BelajarScreen extends StatefulWidget {
  const BelajarScreen({super.key});

  @override
  State<BelajarScreen> createState() => _BelajarScreenState();
}

class _BelajarScreenState extends State<BelajarScreen> {
  List<Materi>? _materi;
  int _jatuhTempo = 0;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final m = await DataService.i.daftarMateri();
      final k = await DataService.i.kartuJatuhTempo();
      if (!mounted) return;
      setState(() {
        _materi = m;
        _jatuhTempo = k.length;
        _galat = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _galat = 'Gagal memuat materi. Periksa koneksi internet.');
    }
  }

  Future<void> _buka(Widget layar) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => layar));
    _muat();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final materi = _materi;

    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.aksen2,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _jatuhTempo == 0
                      ? 'Tidak ada kartu untuk diulas hari ini.'
                      : '$_jatuhTempo kartu siap diulas hari ini.',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed:
                      _jatuhTempo == 0 ? null : () => _buka(const UlasScreen()),
                  icon: const Icon(Icons.style_outlined),
                  label: const Text('Mulai ulas'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _buka(const MateriBaruScreen()),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Tambah materi'),
          ),
          const SizedBox(height: 16),
          if (_galat != null) ...[
            Text(_galat!,
                style:
                    TextStyle(color: p.aksenTua, fontWeight: FontWeight.w800)),
            TextButton(onPressed: _muat, child: const Text('Coba lagi')),
          ] else if (materi == null)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (materi.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Belum ada materi. Tempel catatan atau bahan kuliah, lalu minta AI meringkasnya.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: p.teksRedup),
              ),
            )
          else
            for (final m in materi)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: p.kartu,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: p.pemisah, width: 2),
                ),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  title: Text(m.judul,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800)),
                  subtitle: Text(
                    m.ringkasan == null ? 'Belum diringkas' : 'Sudah diringkas',
                    style: TextStyle(
                        color: p.teksRedup, fontWeight: FontWeight.w700),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _buka(MateriScreen(materi: m)),
                ),
              ),
        ],
      ),
    );
  }
}
