import 'package:flutter_test/flutter_test.dart';
import 'package:lifeloop/logic/lencana.dart';
import 'package:lifeloop/logic/pesan.dart';
import 'package:lifeloop/models/model.dart';

Rencana r(String tanggal, Status s) => Rencana(
    id: '$tanggal$s', tanggal: tanggal, jam: '08:00', judul: 'x', status: s);

void main() {
  test('setiap gaya punya pesan untuk setiap situasi', () {
    for (final g in Gaya.values) {
      for (final s in Situasi.values) {
        expect(pesanGaya[g]![s], isNotEmpty, reason: '$g $s');
      }
    }
  });

  test('sapaan memakai nama yang didaftarkan', () {
    const p = Pengaturan(nama: 'Raihan', gender: Gender.laki, gaya: Gaya.ramah);
    expect(sapaan(p), 'Raihan');
    expect(buatPesan(p, Situasi.pagi), contains('Raihan'));
    expect(buatPesan(p, Situasi.pagi), isNot(contains('{s}')));
  });

  test('gaya santai dan cinta mengikuti jenis kelamin, tanpa kata sisa', () {
    const l = Pengaturan(nama: 'Raihan', gender: Gender.laki, gaya: Gaya.santai);
    const w = Pengaturan(nama: 'Sari', gender: Gender.perempuan, gaya: Gaya.cinta);
    for (final s in Situasi.values) {
      for (var i = 0; i < 20; i++) {
        expect(buatPesan(l, s), allOf(isNot(contains('{')), isNot(contains('}'))));
        expect(buatPesan(w, s), allOf(isNot(contains('{')), isNot(contains('}'))));
      }
    }
    expect(buatPesan(l, Situasi.berhasil), isNot(contains('Kak')));
  });

  test('streak dihitung berturut-turut dari hari ini', () {
    final hari = DateTime(2026, 12, 3);
    final data = [
      r('2026-12-01', Status.berhasil),
      r('2026-12-02', Status.berhasil),
      r('2026-12-03', Status.berhasil),
    ];
    expect(hitungStreak(data, hari), 3);
  });

  test('hari ini belum selesai: streak mulai dari kemarin', () {
    final hari = DateTime(2026, 12, 3);
    final data = [
      r('2026-12-01', Status.berhasil),
      r('2026-12-02', Status.berhasil),
      r('2026-12-03', Status.belum),
    ];
    expect(hitungStreak(data, hari), 2);
  });

  test('hari kosong memutus streak', () {
    final hari = DateTime(2026, 12, 3);
    final data = [r('2026-12-01', Status.berhasil), r('2026-12-03', Status.berhasil)];
    expect(hitungStreak(data, hari), 1);
  });
}
