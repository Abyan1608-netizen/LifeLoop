import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/model.dart';
import '../theme/tema.dart';
import '../widgets/daftar_rencana.dart';

/// Jadwal: pilih hari, lihat dan atur kegiatan dari bangun sampai tidur.
class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  static final _hariPendek = DateFormat('E', 'id_ID');
  DateTime _dipilih = hariIni();
  final _gulir = ScrollController(initialScrollOffset: 3 * 66.0 - 40);

  @override
  void dispose() {
    _gulir.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final awal = hariIni().subtract(const Duration(days: 3));
    final hari = List.generate(17, (i) => awal.add(Duration(days: i)));

    return Column(
      children: [
        SizedBox(
          height: 84,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            itemCount: hari.length,
            controller: _gulir,
            itemBuilder: (_, i) {
              final d = hari[i];
              final terpilih = tgl(d) == tgl(_dipilih);
              final hariIniItu = tgl(d) == tgl(hariIni());
              return Semantics(
                button: true,
                selected: terpilih,
                label: DateFormat('EEEE d MMMM', 'id_ID').format(d),
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Material(
                    color: terpilih ? p.aksen : p.kartu,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setState(() => _dipilih = d),
                      child: Container(
                        width: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: hariIniItu ? p.aksenTua : p.pemisah,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_hariPendek.format(d),
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w700)),
                            Text('${d.day}',
                                style: const TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: DaftarRencana(key: ValueKey(tgl(_dipilih)), hari: _dipilih),
        ),
      ],
    );
  }
}
