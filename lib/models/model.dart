import 'package:intl/intl.dart';

import '../theme/palet.dart';

// ---------- tanggal dan jam ----------

/// '2026-12-02'
String tgl(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

DateTime parseTgl(String s) {
  final p = s.substring(0, 10).split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

DateTime hariIni() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

/// Menggabungkan hari dan jam teks 'HH:mm' menjadi satu waktu.
DateTime gabung(DateTime hari, String jam) {
  final p = jam.split(':');
  return DateTime(
      hari.year, hari.month, hari.day, int.parse(p[0]), int.parse(p[1]));
}

String dua(int n) => n.toString().padLeft(2, '0');

// ---------- pilihan ----------

enum Gender {
  perempuan('Perempuan'),
  laki('Laki-laki'),
  netral('Netral');

  const Gender(this.label);
  final String label;
}

enum Gaya {
  ramah('Ramah'),
  galak('Galak'),
  cinta('Cinta'),
  santai('Santai'),
  tenang('Tenang');

  const Gaya(this.label);
  final String label;
}

enum Status {
  belum('Belum'),
  berhasil('Berhasil'),
  sebagian('Sebagian'),
  dilewati('Dilewati');

  const Status(this.label);
  final String label;
}

// ---------- pengaturan ----------

class Pengaturan {
  const Pengaturan({
    required this.nama,
    this.gender = Gender.netral,
    this.gaya = Gaya.ramah,
    this.tema = TemaWarna.pinkHijau,
    this.bangun = '05:00',
    this.tidur = '22:30',
    this.cekMalam = '21:00',
    this.fokus = 25,
    this.istirahat = 5,
    this.panjang = 15,
    this.sesiPanjang = 4,
    this.pengingat = true,
    this.kejutan = true,
  });

  final String nama;
  final Gender gender;
  final Gaya gaya;
  final TemaWarna tema;
  final String bangun;
  final String tidur;
  final String cekMalam;
  final int fokus;
  final int istirahat;
  final int panjang;
  final int sesiPanjang;
  final bool pengingat;
  final bool kejutan;

  Pengaturan salin({
    String? nama,
    Gender? gender,
    Gaya? gaya,
    TemaWarna? tema,
    String? bangun,
    String? tidur,
    String? cekMalam,
    int? fokus,
    int? istirahat,
    int? panjang,
    int? sesiPanjang,
    bool? pengingat,
    bool? kejutan,
  }) {
    return Pengaturan(
      nama: nama ?? this.nama,
      gender: gender ?? this.gender,
      gaya: gaya ?? this.gaya,
      tema: tema ?? this.tema,
      bangun: bangun ?? this.bangun,
      tidur: tidur ?? this.tidur,
      cekMalam: cekMalam ?? this.cekMalam,
      fokus: fokus ?? this.fokus,
      istirahat: istirahat ?? this.istirahat,
      panjang: panjang ?? this.panjang,
      sesiPanjang: sesiPanjang ?? this.sesiPanjang,
      pengingat: pengingat ?? this.pengingat,
      kejutan: kejutan ?? this.kejutan,
    );
  }

  factory Pengaturan.dariMap(Map<String, dynamic> m) {
    return Pengaturan(
      nama: (m['nama'] ?? '') as String,
      gender: Gender.values.firstWhere((e) => e.name == m['gender'],
          orElse: () => Gender.netral),
      gaya: Gaya.values.firstWhere((e) => e.name == m['gaya'],
          orElse: () => Gaya.ramah),
      tema: TemaWarna.values.firstWhere((e) => e.name == m['tema'],
          orElse: () => TemaWarna.pinkHijau),
      bangun: (m['bangun'] ?? '05:00') as String,
      tidur: (m['tidur'] ?? '22:30') as String,
      cekMalam: (m['cek_malam'] ?? '21:00') as String,
      fokus: (m['fokus_menit'] ?? 25) as int,
      istirahat: (m['istirahat_menit'] ?? 5) as int,
      panjang: (m['istirahat_panjang_menit'] ?? 15) as int,
      sesiPanjang: (m['sesi_sebelum_panjang'] ?? 4) as int,
      pengingat: (m['pengingat_aktif'] ?? true) as bool,
      kejutan: (m['kejutan_aktif'] ?? true) as bool,
    );
  }

  Map<String, dynamic> keMap() => {
        'nama': nama,
        'gender': gender.name,
        'gaya': gaya.name,
        'tema': tema.name,
        'bangun': bangun,
        'tidur': tidur,
        'cek_malam': cekMalam,
        'fokus_menit': fokus,
        'istirahat_menit': istirahat,
        'istirahat_panjang_menit': panjang,
        'sesi_sebelum_panjang': sesiPanjang,
        'pengingat_aktif': pengingat,
        'kejutan_aktif': kejutan,
      };
}

// ---------- jadwal ----------

class Rencana {
  const Rencana({
    required this.id,
    required this.tanggal,
    required this.jam,
    required this.judul,
    required this.status,
  });

  final String id;
  final String tanggal; // yyyy-MM-dd
  final String jam; // HH:mm
  final String judul;
  final Status status;

  factory Rencana.dariMap(Map<String, dynamic> m) => Rencana(
        id: m['id'] as String,
        tanggal: (m['tanggal'] as String).substring(0, 10),
        jam: (m['jam'] as String),
        judul: m['judul'] as String,
        status: Status.values.firstWhere((e) => e.name == m['status'],
            orElse: () => Status.belum),
      );
}

// ---------- belajar ----------

class Materi {
  const Materi({
    required this.id,
    required this.judul,
    required this.isi,
    this.ringkasan,
  });

  final String id;
  final String judul;
  final String isi;
  final String? ringkasan;

  Materi denganRingkasan(String r) =>
      Materi(id: id, judul: judul, isi: isi, ringkasan: r);

  factory Materi.dariMap(Map<String, dynamic> m) => Materi(
        id: m['id'] as String,
        judul: m['judul'] as String,
        isi: (m['isi'] ?? '') as String,
        ringkasan: m['ringkasan'] as String?,
      );
}

class Kartu {
  const Kartu({
    required this.id,
    required this.depan,
    required this.belakang,
    required this.interval,
    required this.ulang,
  });

  final String id;
  final String depan;
  final String belakang;
  final int interval; // hari
  final int ulang;

  factory Kartu.dariMap(Map<String, dynamic> m) => Kartu(
        id: m['id'] as String,
        depan: m['depan'] as String,
        belakang: m['belakang'] as String,
        interval: (m['interval_hari'] ?? 0) as int,
        ulang: (m['ulang'] ?? 0) as int,
      );
}
