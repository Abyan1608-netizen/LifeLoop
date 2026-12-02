import 'package:flutter/material.dart';

import '../services/data_service.dart';
import '../theme/tema.dart';

/// Menambah materi: judul dan isi (tempel dari catatan atau bahan kuliah).
class MateriBaruScreen extends StatefulWidget {
  const MateriBaruScreen({super.key});

  @override
  State<MateriBaruScreen> createState() => _MateriBaruScreenState();
}

class _MateriBaruScreenState extends State<MateriBaruScreen> {
  final _judul = TextEditingController();
  final _isi = TextEditingController();
  bool _menyimpan = false;
  String? _galat;

  @override
  void dispose() {
    _judul.dispose();
    _isi.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_judul.text.trim().isEmpty || _isi.text.trim().isEmpty) {
      setState(() => _galat = 'Isi judul dan materinya dulu.');
      return;
    }
    setState(() {
      _menyimpan = true;
      _galat = null;
    });
    try {
      await DataService.i.tambahMateri(_judul.text.trim(), _isi.text.trim());
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _galat = 'Gagal menyimpan. Periksa koneksi internet.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Scaffold(
      appBar: AppBar(title: const Text('Materi baru')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Judul',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            TextField(
              controller: _judul,
              textCapitalization: TextCapitalization.sentences,
              decoration:
                  const InputDecoration(hintText: 'Contoh: Aljabar relasional'),
            ),
            const SizedBox(height: 16),
            const Text('Materi',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            TextField(
              controller: _isi,
              minLines: 8,
              maxLines: 16,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  hintText: 'Tempel catatan atau bahan belajar di sini'),
            ),
            if (_galat != null) ...[
              const SizedBox(height: 10),
              Text(_galat!,
                  style:
                      TextStyle(color: p.aksenTua, fontWeight: FontWeight.w800)),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _menyimpan ? null : _simpan,
              child: _menyimpan
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 3))
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
