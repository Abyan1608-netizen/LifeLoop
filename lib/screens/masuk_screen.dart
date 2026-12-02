import 'package:flutter/material.dart';

import '../rute.dart';
import '../services/auth_service.dart';
import '../theme/tema.dart';
import '../widgets/isian.dart';
import '../widgets/kotak_merek.dart';

class MasukScreen extends StatefulWidget {
  const MasukScreen({super.key});

  @override
  State<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends State<MasukScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  bool _memproses = false;
  String? _galat;

  @override
  void dispose() {
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _selesai(Future<String?> Function() aksi) async {
    setState(() {
      _memproses = true;
      _galat = null;
    });
    final galat = await aksi();
    if (!mounted) return;
    setState(() => _memproses = false);
    if (galat == null) {
      Navigator.of(context).pushReplacementNamed(Rute.beranda);
    } else {
      setState(() => _galat = galat);
    }
  }

  void _masuk() {
    if (!_form.currentState!.validate()) return;
    _selesai(() => AuthService.instance
        .masuk(_email.text.trim(), _sandi.text));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const KotakMerek(
              judul: 'LifeLoop',
              subjudul: 'Belajar dan atur harimu, dari bangun sampai tidur',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selamat datang kembali',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 16),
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
                      textInputAction: TextInputAction.done,
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Masukkan kata sandi'
                          : null,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => ScaffoldMessenger.of(context)
                            .showSnackBar(const SnackBar(
                          content: Text('Pemulihan kata sandi menyusul.'),
                        )),
                        child: const Text('Lupa kata sandi?'),
                      ),
                    ),
                    if (_galat != null) ...[
                      Text(
                        _galat!,
                        style: TextStyle(
                          color: p.aksenTua,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    FilledButton(
                      onPressed: _memproses ? null : _masuk,
                      child: _memproses
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 3),
                            )
                          : const Text('Masuk'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: Divider(color: p.pemisah, thickness: 2)),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('atau',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        Expanded(child: Divider(color: p.pemisah, thickness: 2)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _memproses
                          ? null
                          : () => _selesai(
                              AuthService.instance.masukDenganGoogle),
                      icon: const Icon(Icons.g_mobiledata_rounded, size: 32),
                      label: const Text('Masuk dengan Google'),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text('Belum punya akun?',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          TextButton(
                            onPressed: () => Navigator.of(context)
                                .pushReplacementNamed(Rute.daftar),
                            child: const Text('Daftar'),
                          ),
                        ],
                      ),
                    ),
                    if (!AuthService.terhubung)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Mode demo: Supabase belum dihubungkan, jadi semua login dianggap berhasil.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: p.teksRedup),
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
