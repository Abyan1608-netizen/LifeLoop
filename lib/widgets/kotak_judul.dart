import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/tema.dart';

/// Kotak berwarna di bagian atas layar setelah masuk:
/// nama fitur, lalu hari, tanggal, dan jam kecil di bawahnya.
class KotakJudul extends StatefulWidget {
  const KotakJudul({super.key, required this.judul});

  final String judul;

  @override
  State<KotakJudul> createState() => _KotakJudulState();
}

class _KotakJudulState extends State<KotakJudul> {
  static final _tanggal = DateFormat('EEEE, d MMMM y', 'id_ID');
  static final _jam = DateFormat('HH:mm');

  late DateTime _sekarang;
  Timer? _pewaktu;

  @override
  void initState() {
    super.initState();
    _sekarang = DateTime.now();
    _pewaktu = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() => _sekarang = DateTime.now());
    });
  }

  @override
  void dispose() {
    _pewaktu?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        24,
        MediaQuery.of(context).padding.top + 16,
        24,
        16,
      ),
      decoration: BoxDecoration(
        color: p.aksen,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.judul,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            '${_tanggal.format(_sekarang)} · ${_jam.format(_sekarang)}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
