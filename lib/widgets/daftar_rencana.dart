import 'package:flutter/material.dart';

import '../logic/pencapaian.dart';
import '../logic/pesan.dart';
import '../models/model.dart';
import '../services/data_service.dart';
import '../services/notif_service.dart';
import '../services/pengaturan_store.dart';
import '../theme/tema.dart';
import 'selamat.dart';
import 'status_ui.dart';

/// Daftar kegiatan satu hari: dari bangun sampai tidur, dengan status tiap kegiatan.
/// Dipakai di layar Hari Ini dan Jadwal.
class DaftarRencana extends StatefulWidget {
  const DaftarRencana({super.key, required this.hari, this.header = const []});

  final DateTime hari;
  final List<Widget> header;

  @override
  State<DaftarRencana> createState() => _DaftarRencanaState();
}

class _DaftarRencanaState extends State<DaftarRencana> {
  List<Rencana>? _data;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void didUpdateWidget(covariant DaftarRencana old) {
    super.didUpdateWidget(old);
    if (tgl(old.hari) != tgl(widget.hari)) _muat();
  }

  Future<void> _muat() async {
    try {
      final d = await DataService.i.rencanaTanggal(tgl(widget.hari));
      if (!mounted) return;
      setState(() {
        _data = d;
        _galat = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _galat = 'Gagal memuat jadwal. Periksa koneksi internet.');
    }
  }

  Future<void> _tambah() async {
    final hasil = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const _DialogTambah(),
    );
    if (hasil == null || !mounted) return;
    try {
      await DataService.i.tambahRencana(tgl(widget.hari), hasil.$2, hasil.$1);
      await _muat();
      NotifService.i.sinkron();
    } catch (_) {
      _kabari('Gagal menyimpan kegiatan.');
    }
  }

  void _kabari(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _pilihStatus(Rencana r) async {
    final hasil = await showModalBottomSheet<Object>(
      context: context,
      builder: (c) {
        final p = c.palet;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(r.judul,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              for (final s in Status.values)
                ListTile(
                  leading: Icon(ikonStatus(s), color: p.aksenTua),
                  title: Text(s.label,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  selected: s == r.status,
                  onTap: () => Navigator.pop(c, s),
                ),
              ListTile(
                leading: Icon(Icons.delete_outline_rounded, color: p.aksenTua),
                title: const Text('Hapus kegiatan',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () => Navigator.pop(c, 'hapus'),
              ),
            ],
          ),
        );
      },
    );
    if (hasil == null || !mounted) return;
    try {
      if (hasil == 'hapus') {
        await DataService.i.hapusRencana(r.id);
        await _muat();
        NotifService.i.sinkron();
      } else if (hasil is Status) {
        await DataService.i.ubahStatus(r.id, hasil);
        await _muat();
        NotifService.i.sinkron();
        if (hasil == Status.berhasil) await _rayakan();
      }
    } catch (_) {
      _kabari('Gagal menyimpan perubahan.');
    }
  }

  Future<void> _rayakan() async {
    final p = PengaturanStore.i.nilai;
    if (p == null) return;
    final hasil = await periksaPencapaian();
    if (!mounted || !p.kejutan) return;
    final hariIniDilihat = tgl(widget.hari) == tgl(hariIni());
    if (hasil.hariSempurna && hariIniDilihat) {
      await tampilkanSelamat(context,
          judul: 'Semua selesai!',
          pesan: buatPesan(p, Situasi.hariSempurna),
          lencana: hasil.lencanaBaru);
    } else if (hasil.lencanaBaru.isNotEmpty) {
      await tampilkanSelamat(context,
          judul: 'Kerja bagus!',
          pesan: buatPesan(p, Situasi.berhasil),
          lencana: hasil.lencanaBaru);
    } else {
      _kabari(buatPesan(p, Situasi.berhasil));
    }
  }

  Widget _jangkar(IconData ikon, String teks, String jam) {
    final p = context.palet;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(ikon, color: p.aksenTua),
          const SizedBox(width: 10),
          Text(teks,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: p.teksRedup)),
          const Spacer(),
          Text(jam,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: p.teksRedup)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final pengaturan = PengaturanStore.i.nilai;
    final data = _data;

    final isi = <Widget>[...widget.header];
    if (_galat != null) {
      isi.add(Text(_galat!,
          style: TextStyle(color: p.aksenTua, fontWeight: FontWeight.w800)));
      isi.add(TextButton(onPressed: _muat, child: const Text('Coba lagi')));
    } else if (data == null) {
      isi.add(const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ));
    } else {
      if (pengaturan != null) {
        isi.add(_jangkar(
            Icons.wb_sunny_outlined, 'Bangun', pengaturan.bangun));
      }
      if (data.isEmpty) {
        isi.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(
            'Belum ada kegiatan. Tambahkan yang pertama.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: p.teksRedup),
          ),
        ));
      }
      for (final r in data) {
        isi.add(Semantics(
          button: true,
          label: '${r.jam} ${r.judul}, ${r.status.label}. Ketuk untuk mengubah.',
          excludeSemantics: true,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: warnaStatus(p, r.status),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.pemisah, width: 2),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _pilihStatus(r),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Text(r.jam,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(r.judul,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(ikonStatus(r.status), color: p.teks),
                        Text(r.status.label,
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ));
      }
      isi.add(const SizedBox(height: 4));
      isi.add(OutlinedButton.icon(
        onPressed: _tambah,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah kegiatan'),
      ));
      if (pengaturan != null) {
        isi.add(const SizedBox(height: 8));
        isi.add(_jangkar(Icons.nightlight_outlined, 'Tidur', pengaturan.tidur));
      }
    }

    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: isi,
      ),
    );
  }
}


/// Dialog tambah kegiatan. Kolom isiannya dimiliki dan dibuang oleh dialog ini
/// sendiri, supaya tidak dibuang saat dialog masih dianimasikan menutup.
class _DialogTambah extends StatefulWidget {
  const _DialogTambah();

  @override
  State<_DialogTambah> createState() => _DialogTambahState();
}

class _DialogTambahState extends State<_DialogTambah> {
  final _judul = TextEditingController();
  TimeOfDay _jam = const TimeOfDay(hour: 8, minute: 0);

  @override
  void dispose() {
    _judul.dispose();
    super.dispose();
  }

  void _simpan() {
    final j = _judul.text.trim();
    if (j.isEmpty) return;
    Navigator.of(context).pop((j, '${dua(_jam.hour)}:${dua(_jam.minute)}'));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah kegiatan'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _judul,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _simpan(),
            decoration: const InputDecoration(hintText: 'Nama kegiatan'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final t = await showTimePicker(context: context, initialTime: _jam);
              if (t != null && mounted) setState(() => _jam = t);
            },
            icon: const Icon(Icons.schedule_rounded),
            label: Text('${dua(_jam.hour)}:${dua(_jam.minute)}'),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal')),
        TextButton(onPressed: _simpan, child: const Text('Simpan')),
      ],
    );
  }
}
