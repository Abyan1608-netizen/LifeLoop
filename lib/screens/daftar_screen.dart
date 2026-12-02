import 'package:flutter/material.dart';

import '../rute.dart';
import '../services/auth_service.dart';
import '../theme/tema.dart';
import '../widgets/isian.dart';
import '../widgets/kotak_merek.dart';

class DaftarScreen extends StatefulWidget {
  const DaftarScreen({super.key});

  @override
  State<DaftarScreen> createState() => _DaftarScreenState();
}

class _DaftarScreenState extends State<DaftarScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  bool _setuju = false;
  bool _memproses = false;
  String? _galat;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    if (!_form.currentState!.validate()) return;
    if (!_setuju) {
      setState(() => _galat = 'Centang persetujuan dulu untuk melanjutkan.');
      return;
    }
    setState(() {
      _memproses = true;
      _galat = null;
    });
    final hasil = await AuthService.instance
        .daftar(_nama.text.trim(), _email.text.trim(), _sandi.text);
    if (!mounted) return;
    setState(() {
      _memproses = false;
      _galat = hasil.galat;
    });
    // Bila akun langsung aktif, pendengar login di app.dart yang memindahkan layar.
    if (hasil.galat == null && hasil.perluKonfirmasi) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Akun dibuat. Buka email untuk konfirmasi, lalu masuk.'),
      ));
      Navigator.of(context).pushReplacementNamed(Rute.masuk);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            KotakMerek(
              judul: 'Buat akun',
              subjudul: 'Mulai atur belajar dan harimu',
              warna: p.aksen2,
              ukuranLogo: 48,
              ukuranJudul: 28,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Isian(
                      label: 'Nama',
                      hint: 'Nama panggilanmu',
                      controller: _nama,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Isi namamu'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Isian(
                      label: 'Email',
                      hint: 'nama@email.com',
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || !v.contains('@'))
                          ? 'Masukkan email yang benar'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Isian(
                      label: 'Kata sandi',
                      controller: _sandi,
                      sandi: true,
                      bantuan: 'Minimal 8 karakter',
                      textInputAction: TextInputAction.done,
                      validator: (v) => (v == null || v.length < 8)
                          ? 'Kata sandi minimal 8 karakter'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _setuju = !_setuju),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _setuju,
                              onChanged: (v) =>
                                  setState(() => _setuju = v ?? false),
                            ),
                            const Expanded(
                              child: Text(
                                'Saya setuju dengan syarat penggunaan dan kebijakan privasi.',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_galat != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _galat!,
                        style: TextStyle(
                          color: p.aksenTua,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: _memproses ? null : _daftar,
                      child: _memproses
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 3),
                            )
                          : const Text('Daftar'),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text('Sudah punya akun?',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          TextButton(
                            onPressed: () => Navigator.of(context)
                                .pushReplacementNamed(Rute.masuk),
                            child: const Text('Masuk'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
