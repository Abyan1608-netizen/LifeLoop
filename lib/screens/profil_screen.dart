import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../logic/pesan.dart';
import '../models/model.dart';
import '../services/auth_service.dart';
import '../services/pengaturan_store.dart';
import '../theme/palet.dart';
import '../theme/tema.dart';

/// Profil: semua pengaturan aplikasi.
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final _store = PengaturanStore.i;
  String _contoh = '';

  @override
  void initState() {
    super.initState();
    _contoh = buatPesan(_store.nilai!, Situasi.berhasil);
  }

  void _ubah(Pengaturan baru) {
    _store.ubah(baru);
    setState(() => _contoh = buatPesan(baru, Situasi.berhasil));
  }

  Future<void> _ubahNama(Pengaturan p) async {
    final hasil = await showDialog<String>(
      context: context,
      builder: (_) => _DialogNama(awal: p.nama),
    );
    if (hasil != null && hasil.isNotEmpty) _ubah(p.salin(nama: hasil));
  }

  Future<void> _pilihJam(String sekarang, void Function(String) simpan) async {
    final bagian = sekarang.split(':');
    final t = await showTimePicker(
      context: context,
      initialTime:
          TimeOfDay(hour: int.parse(bagian[0]), minute: int.parse(bagian[1])),
    );
    if (t != null) simpan('${dua(t.hour)}:${dua(t.minute)}');
  }

  Future<void> _pilihAngka(String judul, List<int> pilihan, int sekarang,
      String satuan, void Function(int) simpan) async {
    final n = await showDialog<int>(
      context: context,
      builder: (d) => SimpleDialog(
        title: Text(judul),
        children: [
          for (final v in pilihan)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(d, v),
              child: Text(
                '$v $satuan${v == sekarang ? '  ✓' : ''}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: v == sekarang ? FontWeight.w800 : FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
    if (n != null) simpan(n);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final p = context.palet;
        final tema = context.tema;
        final s = _store.nilai!;
        final email =
            Supabase.instance.client.auth.currentUser?.email ?? '';

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _Grup('Akun', [
              _Baris(ikon: Icons.person_outline, judul: 'Nama', nilai: s.nama,
                  onTap: () => _ubahNama(s)),
              _Baris(ikon: Icons.mail_outline, judul: 'Email', nilai: email),
            ]),
            _Grup('Jadwal hidup', [
              _Baris(
                ikon: Icons.wb_sunny_outlined,
                judul: 'Jam bangun',
                nilai: s.bangun,
                onTap: () =>
                    _pilihJam(s.bangun, (v) => _ubah(s.salin(bangun: v))),
              ),
              _Baris(
                ikon: Icons.nightlight_outlined,
                judul: 'Jam tidur',
                nilai: s.tidur,
                onTap: () =>
                    _pilihJam(s.tidur, (v) => _ubah(s.salin(tidur: v))),
              ),
            ]),
            _Grup('Timer fokus (Pomodoro)', [
              _Baris(
                ikon: Icons.timer_outlined,
                judul: 'Lama fokus',
                nilai: '${s.fokus} menit',
                onTap: () => _pilihAngka('Lama fokus',
                    [15, 20, 25, 30, 45, 50, 60], s.fokus, 'menit',
                    (v) => _ubah(s.salin(fokus: v))),
              ),
              _Baris(
                ikon: Icons.free_breakfast_outlined,
                judul: 'Istirahat pendek',
                nilai: '${s.istirahat} menit',
                onTap: () => _pilihAngka('Istirahat pendek', [3, 5, 10],
                    s.istirahat, 'menit', (v) => _ubah(s.salin(istirahat: v))),
              ),
              _Baris(
                ikon: Icons.weekend_outlined,
                judul: 'Istirahat panjang',
                nilai: '${s.panjang} menit',
                onTap: () => _pilihAngka('Istirahat panjang',
                    [10, 15, 20, 30], s.panjang, 'menit',
                    (v) => _ubah(s.salin(panjang: v))),
              ),
              _Baris(
                ikon: Icons.repeat_rounded,
                judul: 'Istirahat panjang setiap',
                nilai: '${s.sesiPanjang} sesi',
                onTap: () => _pilihAngka('Setiap berapa sesi', [2, 3, 4, 5, 6],
                    s.sesiPanjang, 'sesi', (v) => _ubah(s.salin(sesiPanjang: v))),
              ),
            ]),
            _Grup('Semangat dan motivasi', [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Jenis kelamin',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: p.teksRedup)),
                ),
              ),
              _Pilihan<Gender>(
                nilai: Gender.values,
                dipilih: s.gender,
                label: (g) => g.label,
                onPilih: (g) => _ubah(s.salin(gender: g)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Gaya pesan',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: p.teksRedup)),
                ),
              ),
              _Pilihan<Gaya>(
                nilai: Gaya.values,
                dipilih: s.gaya,
                label: (g) => g.label,
                onPilih: (g) => _ubah(s.salin(gaya: g)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.aksen2,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(_contoh,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: TextButton(
                    onPressed: () => setState(
                        () => _contoh = buatPesan(s, Situasi.berhasil)),
                    child: const Text('Contoh pesan lain'),
                  ),
                ),
              ),
              _Saklar(
                ikon: Icons.celebration_outlined,
                judul: 'Kejutan perayaan',
                nilai: s.kejutan,
                onUbah: (v) => _ubah(s.salin(kejutan: v)),
              ),
            ]),
            _Grup('Pengingat', [
              _Saklar(
                ikon: Icons.notifications_outlined,
                judul: 'Pengingat dan semangat',
                nilai: s.pengingat,
                onUbah: (v) => _ubah(s.salin(pengingat: v)),
              ),
              _Baris(
                ikon: Icons.fact_check_outlined,
                judul: 'Cek capaian malam',
                nilai: s.cekMalam,
                onTap: () => _pilihJam(
                    s.cekMalam, (v) => _ubah(s.salin(cekMalam: v))),
              ),
            ]),
            _Grup('Tampilan', [
              for (final w in TemaWarna.values)
                _PilihanWarna(
                  palet: Palet.dari(w),
                  dipilih: tema.warna == w,
                  onTap: () {
                    tema.ganti(w);
                    _ubah(s.salin(tema: w));
                  },
                ),
            ]),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => AuthService.instance.keluar(),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar'),
            ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }
}

class _Grup extends StatelessWidget {
  const _Grup(this.judul, this.anak);

  final String judul;
  final List<Widget> anak;

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(judul,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ),
          Container(
            decoration: BoxDecoration(
              color: p.kartu,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.pemisah, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(children: anak),
          ),
        ],
      ),
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris(
      {required this.ikon, required this.judul, required this.nilai, this.onTap});

  final IconData ikon;
  final String judul;
  final String nilai;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return ListTile(
      leading: Icon(ikon, color: p.aksenTua),
      title: Text(judul, style: const TextStyle(fontWeight: FontWeight.w700)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: Text(nilai,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontWeight: FontWeight.w800, color: p.teksRedup)),
          ),
          if (onTap != null) const Icon(Icons.chevron_right_rounded),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _Saklar extends StatelessWidget {
  const _Saklar(
      {required this.ikon,
      required this.judul,
      required this.nilai,
      required this.onUbah});

  final IconData ikon;
  final String judul;
  final bool nilai;
  final ValueChanged<bool> onUbah;

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return SwitchListTile(
      secondary: Icon(ikon, color: p.aksenTua),
      title: Text(judul, style: const TextStyle(fontWeight: FontWeight.w700)),
      value: nilai,
      onChanged: onUbah,
    );
  }
}

class _Pilihan<T> extends StatelessWidget {
  const _Pilihan({
    required this.nilai,
    required this.dipilih,
    required this.label,
    required this.onPilih,
  });

  final List<T> nilai;
  final T dipilih;
  final String Function(T) label;
  final ValueChanged<T> onPilih;

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        spacing: 8,
        children: [
          for (final v in nilai)
            ChoiceChip(
              label: Text(label(v)),
              selected: v == dipilih,
              onSelected: (_) => onPilih(v),
              selectedColor: p.aksen,
              backgroundColor: p.latar,
              checkmarkColor: p.teks,
              side: BorderSide(
                  color: v == dipilih ? p.aksenTua : p.garis, width: 2),
              labelStyle: TextStyle(
                  color: p.teks, fontWeight: FontWeight.w800, fontSize: 14),
            ),
        ],
      ),
    );
  }
}

class _PilihanWarna extends StatelessWidget {
  const _PilihanWarna(
      {required this.palet, required this.dipilih, required this.onTap});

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
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              _Bulat(palet.aksen),
              const SizedBox(width: 6),
              _Bulat(palet.aksen2),
              const SizedBox(width: 14),
              Expanded(
                child: Text(palet.nama,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
              ),
              if (dipilih) Icon(Icons.check_circle_rounded, color: p.aksenTua),
            ],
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


/// Dialog ubah nama; kolom isiannya dibuang oleh dialog ini sendiri.
class _DialogNama extends StatefulWidget {
  const _DialogNama({required this.awal});
  final String awal;

  @override
  State<_DialogNama> createState() => _DialogNamaState();
}

class _DialogNamaState extends State<_DialogNama> {
  late final TextEditingController _c = TextEditingController(text: widget.awal);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nama'),
      content: TextField(
        controller: _c,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(hintText: 'Nama panggilan'),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal')),
        TextButton(
            onPressed: () => Navigator.of(context).pop(_c.text.trim()),
            child: const Text('Simpan')),
      ],
    );
  }
}
