import 'dart:async';

import 'package:flutter/material.dart';

import '../logic/pencapaian.dart';
import '../logic/pesan.dart';
import '../models/model.dart';
import '../services/data_service.dart';
import '../services/notif_service.dart';
import '../services/pengaturan_store.dart';
import '../theme/tema.dart';
import '../widgets/selamat.dart';

enum Fase { fokus, istirahat, panjang }

/// Timer Pomodoro: fokus, istirahat pendek, dan istirahat panjang setelah
/// beberapa sesi (semua durasinya diatur di Profil).
class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  final Pengaturan _p = PengaturanStore.i.nilai!;
  Fase _fase = Fase.fokus;
  late int _sisa;
  bool _jalan = false;
  DateTime? _akhir;
  Timer? _pewaktu;
  int _selesai = 0;

  @override
  void initState() {
    super.initState();
    _sisa = _durasi(_fase);
  }

  @override
  void dispose() {
    _pewaktu?.cancel();
    super.dispose();
  }

  int _durasi(Fase f) => switch (f) {
        Fase.fokus => _p.fokus * 60,
        Fase.istirahat => _p.istirahat * 60,
        Fase.panjang => _p.panjang * 60,
      };

  String _namaFase(Fase f) => switch (f) {
        Fase.fokus => 'Fokus',
        Fase.istirahat => 'Istirahat',
        Fase.panjang => 'Istirahat panjang',
      };

  void _mulai() {
    _akhir = DateTime.now().add(Duration(seconds: _sisa));
    _pewaktu?.cancel();
    _pewaktu = Timer.periodic(const Duration(seconds: 1), (_) => _tik());
    setState(() => _jalan = true);
    // Pengingat di HP supaya tetap berbunyi bila layar mati atau app ditutup.
    NotifService.i.jadwalkanSelesaiFokus(
      _akhir!,
      _fase == Fase.fokus ? 'Sesi fokus selesai' : 'Istirahat selesai',
      buatPesan(_p, _fase == Fase.fokus ? Situasi.selesaiFokus : Situasi.siang),
    );
  }

  void _jeda() {
    _pewaktu?.cancel();
    NotifService.i.batalkan(NotifService.idSelesaiFokus);
    setState(() => _jalan = false);
  }

  void _ulang() {
    _jeda();
    setState(() => _sisa = _durasi(_fase));
  }

  void _tik() {
    final ms = _akhir!.difference(DateTime.now()).inMilliseconds;
    if (ms <= 0) {
      _selesaiFase();
    } else {
      setState(() => _sisa = (ms / 1000).ceil());
    }
  }

  void _lewati() {
    _jeda();
    _pindahFase(_fase);
  }

  /// Pindah ke fase berikutnya tanpa menghitung sesi.
  void _pindahFase(Fase dari) {
    final berikut = dari == Fase.fokus
        ? ((_selesai > 0 && _selesai % _p.sesiPanjang == 0)
            ? Fase.panjang
            : Fase.istirahat)
        : Fase.fokus;
    setState(() {
      _fase = berikut;
      _sisa = _durasi(berikut);
      _jalan = false;
    });
  }

  Future<void> _selesaiFase() async {
    _pewaktu?.cancel();
    NotifService.i.batalkan(NotifService.idSelesaiFokus);
    final tadiFokus = _fase == Fase.fokus;
    if (tadiFokus) {
      _selesai++;
      try {
        await DataService.i.catatSesiFokus(_p.fokus);
      } catch (_) {}
    }
    if (!mounted) return;
    _pindahFase(_fase);
    if (!tadiFokus) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Istirahat selesai. Siap fokus lagi?')));
      return;
    }
    var baru = <String>[];
    try {
      baru = (await periksaPencapaian()).lencanaBaru;
    } catch (_) {}
    if (!mounted) return;
    final pesan = buatPesan(_p, Situasi.selesaiFokus);
    if (_p.kejutan) {
      await tampilkanSelamat(context,
          judul: 'Sesi selesai!', pesan: pesan, lencana: baru);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final total = _durasi(_fase);
    final menit = dua(_sisa ~/ 60);
    final detik = dua(_sisa % 60);

    return Scaffold(
      appBar: AppBar(title: const Text('Timer fokus')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: _fase == Fase.fokus ? p.aksen : p.aksen2,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(_namaFase(_fase),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
              ),
              const Spacer(),
              Semantics(
                label: 'Sisa waktu $menit menit $detik detik',
                excludeSemantics: true,
                child: SizedBox(
                  width: 260,
                  height: 260,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: total == 0 ? 0 : 1 - _sisa / total,
                        strokeWidth: 14,
                        backgroundColor: p.kartu,
                        color: p.aksenTua,
                      ),
                      Center(
                        child: Text('$menit:$detik',
                            style: const TextStyle(
                                fontSize: 56, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Sesi fokus selesai: $_selesai',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: p.teksRedup)),
              const Spacer(),
              Row(
                children: [
                  IconButton.outlined(
                    tooltip: 'Ulang dari awal',
                    onPressed: _ulang,
                    icon: const Icon(Icons.replay_rounded),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _jalan ? _jeda : _mulai,
                      icon: Icon(_jalan
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded),
                      label: Text(_jalan ? 'Jeda' : 'Mulai'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton.outlined(
                    tooltip: 'Lewati ke fase berikutnya',
                    onPressed: _lewati,
                    icon: const Icon(Icons.skip_next_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
