import 'dart:math';

import 'package:flutter/material.dart';

import '../logic/lencana.dart';
import '../theme/tema.dart';

/// Kejutan perayaan: kertas warna jatuh, pesan semangat, dan lencana baru.
Future<void> tampilkanSelamat(
  BuildContext context, {
  required String judul,
  required String pesan,
  List<String> lencana = const [],
}) {
  return showDialog<void>(
    context: context,
    useSafeArea: false,
    builder: (c) {
      final p = c.palet;
      // Kertas warna digambar di seluruh layar (di belakang dan di depan kartu),
      // jadi jatuh sampai ke bawah layar dan tidak terpotong kartu.
      return Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: Dialog(
              backgroundColor: p.latar,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                          color: p.aksen, shape: BoxShape.circle),
                      child: Icon(Icons.celebration_rounded,
                          size: 44, color: p.teks),
                    ),
                    const SizedBox(height: 16),
                    Text(judul,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(pesan,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    for (final k in lencana)
                      if (semuaLencana[k] != null)
                        Container(
                          margin: const EdgeInsets.only(top: 14),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: p.aksen2,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(semuaLencana[k]!.ikon, color: p.teks),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  'Lencana baru: ${semuaLencana[k]!.nama}',
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                        ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => Navigator.of(c).pop(),
                      child: const Text('Lanjut'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Positioned.fill(child: IgnorePointer(child: Konfeti())),
        ],
      );
    },
  );
}

class _Butir {
  _Butir(Random r)
      : x = r.nextDouble(),
        tunda = r.nextDouble() * 0.4,
        kecepatan = 0.6 + r.nextDouble() * 0.6,
        putar = r.nextDouble() * 6,
        ukuran = 8 + r.nextDouble() * 8,
        warna = r.nextInt(4);

  final double x;
  final double tunda;
  final double kecepatan;
  final double putar;
  final double ukuran;
  final int warna;
}

/// Kertas warna yang jatuh sekali selama sekitar 3 detik.
class Konfeti extends StatefulWidget {
  const Konfeti({super.key});

  @override
  State<Konfeti> createState() => _KonfetiState();
}

class _KonfetiState extends State<Konfeti> with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final List<_Butir> _butir;

  @override
  void initState() {
    super.initState();
    final r = Random();
    _butir = List.generate(40, (_) => _Butir(r));
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    )..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final warna = [p.aksen, p.aksen2, p.aksenTua, p.hijauTua];
    return CustomPaint(painter: _Pelukis(_anim, _butir, warna));
  }
}

class _Pelukis extends CustomPainter {
  _Pelukis(this.anim, this.butir, this.warna) : super(repaint: anim);

  final Animation<double> anim;
  final List<_Butir> butir;
  final List<Color> warna;

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    for (final b in butir) {
      final mulai = (t - b.tunda) * b.kecepatan;
      if (mulai <= 0 || mulai >= 1) continue;
      final y = mulai * (size.height + 30) - 15;
      final paint = Paint()..color = warna[b.warna];
      canvas.save();
      canvas.translate(b.x * size.width, y);
      canvas.rotate(b.putar * t * 6);
      canvas.drawRect(
        Rect.fromCenter(
            center: Offset.zero, width: b.ukuran, height: b.ukuran * 0.5),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _Pelukis old) => false;
}
