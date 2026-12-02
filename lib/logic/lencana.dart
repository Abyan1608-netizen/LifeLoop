import 'package:flutter/material.dart';

import '../models/model.dart';

class Lencana {
  const Lencana(this.nama, this.syarat, this.ikon);
  final String nama;
  final String syarat;
  final IconData ikon;
}

const semuaLencana = <String, Lencana>{
  'langkah_pertama':
      Lencana('Langkah pertama', 'Selesaikan satu kegiatan', Icons.flag_rounded),
  'fokus_pertama':
      Lencana('Fokus pertama', 'Selesaikan satu sesi fokus', Icons.timer_rounded),
  'fokus_empat': Lencana('Empat sesi', 'Empat sesi fokus dalam sehari',
      Icons.hourglass_bottom_rounded),
  'hari_sempurna': Lencana('Hari sempurna',
      'Semua kegiatan berhasil (minimal tiga)', Icons.star_rounded),
  'streak_3': Lencana('3 hari beruntun', 'Tiga hari berturut-turut',
      Icons.local_fire_department_rounded),
  'streak_7': Lencana('7 hari beruntun', 'Tujuh hari berturut-turut',
      Icons.whatshot_rounded),
  'streak_30': Lencana('30 hari beruntun', 'Tiga puluh hari berturut-turut',
      Icons.emoji_events_rounded),
};

/// Sebuah hari dihitung berhasil bila ada kegiatan dan nilainya minimal setengah
/// (berhasil = 1, sebagian = 0,5), dengan sedikitnya satu yang berhasil atau sebagian.
bool hariBerhasil(List<Rencana> hari) {
  if (hari.isEmpty) return false;
  var nilai = 0.0;
  var ada = false;
  for (final r in hari) {
    if (r.status == Status.berhasil) {
      nilai += 1;
      ada = true;
    } else if (r.status == Status.sebagian) {
      nilai += 0.5;
      ada = true;
    }
  }
  return ada && nilai * 2 >= hari.length;
}

/// Jumlah hari berhasil berturut-turut sampai [hari]. Bila hari ini belum
/// memenuhi syarat, penghitungan dimulai dari kemarin.
int hitungStreak(List<Rencana> semua, DateTime hari) {
  final perHari = <String, List<Rencana>>{};
  for (final r in semua) {
    perHari.putIfAbsent(r.tanggal, () => []).add(r);
  }
  bool ok(DateTime d) => hariBerhasil(perHari[tgl(d)] ?? const []);

  var d = DateTime(hari.year, hari.month, hari.day);
  if (!ok(d)) d = d.subtract(const Duration(days: 1));
  var streak = 0;
  while (ok(d)) {
    streak++;
    d = d.subtract(const Duration(days: 1));
  }
  return streak;
}
