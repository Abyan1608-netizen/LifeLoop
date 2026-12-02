import 'dart:math';

import '../models/model.dart';

/// Kapan pesan semangat dipakai.
enum Situasi {
  pagi,
  siang,
  berhasil,
  sebagian,
  belum,
  selesaiFokus,
  hariSempurna,
  cekMalam,
  tidur,
  istirahat,
}

/// Sapaan selalu memakai nama yang ditulis pengguna saat daftar (bisa diubah di Profil).
String sapaan(Pengaturan p) {
  final n = p.nama.trim();
  return n.isEmpty ? 'kamu' : n;
}

final _acak = Random();

String buatPesan(Pengaturan p, Situasi s) {
  final daftar = pesanGaya[p.gaya]![s]!;
  final teks = daftar[_acak.nextInt(daftar.length)];
  return teks.replaceAll('{s}', sapaan(p));
}

const pesanGaya = <Gaya, Map<Situasi, List<String>>>{
  Gaya.ramah: {
    Situasi.pagi: [
      'Selamat pagi, {s}! Hari baru, kesempatan baru. Yuk mulai pelan-pelan.',
      'Pagi, {s}! Kamu pasti bisa menjalani hari ini dengan baik.',
    ],
    Situasi.siang: ['Semangat terus ya, {s}. Satu langkah kecil sudah berarti.'],
    Situasi.berhasil: [
      'Hebat, {s}! Satu tugas selesai.',
      'Terima kasih sudah berusaha, {s}. Kamu keren!',
    ],
    Situasi.sebagian: [
      'Tidak apa-apa baru sebagian, {s}. Yang penting sudah mulai.'
    ],
    Situasi.belum: [
      'Hari ini belum semua selesai, {s}, dan itu wajar. Besok kita coba lagi ya.'
    ],
    Situasi.selesaiFokus: [
      'Satu sesi fokus selesai, {s}. Hebat! Waktunya istirahat sebentar.',
      'Kerja bagus, {s}! Minum dulu ya.',
    ],
    Situasi.hariSempurna: ['Semua tugas hari ini selesai, {s}! Bangga sekali.'],
    Situasi.cekMalam: [
      'Hai {s}, yuk lihat capaian hari ini dan tandai yang sudah selesai.'
    ],
    Situasi.tidur: [
      'Waktunya istirahat, {s}. Terima kasih untuk hari ini, tidur yang nyenyak ya.'
    ],
    Situasi.istirahat: ['Istirahat dulu, {s}. Regangkan badan dan minum air.'],
  },
  Gaya.galak: {
    Situasi.pagi: [
      'Bangun, {s}! Hari ini tidak akan beres sendiri. Mulai dari tugas pertama sekarang.'
    ],
    Situasi.siang: [
      'Jangan bengong, {s}! Tugas berikutnya tidak akan mengerjakan dirinya sendiri.'
    ],
    Situasi.berhasil: [
      'Bagus, {s}. Satu beres. Jangan berhenti, masih ada yang menunggu.'
    ],
    Situasi.sebagian: [
      'Baru sebagian, {s}. Selesaikan sisanya, jangan setengah-setengah!'
    ],
    Situasi.belum: [
      'Masih ada yang belum disentuh, {s}. Besok tidak boleh begini lagi.'
    ],
    Situasi.selesaiFokus: [
      'Sesi selesai, {s}. Istirahat sebentar, lalu kembali fokus.'
    ],
    Situasi.hariSempurna: [
      'Semua beres hari ini, {s}. Pertahankan, jangan kendor besok.'
    ],
    Situasi.cekMalam: [
      'Sudah malam, {s}. Periksa capaianmu dan tandai yang sudah selesai dengan jujur.'
    ],
    Situasi.tidur: ['Waktunya tidur, {s}. Tidur cukup itu bagian dari disiplin.'],
    Situasi.istirahat: ['Istirahat, {s}. Berdiri, minum air, lima menit saja.'],
  },
  Gaya.cinta: {
    Situasi.pagi: [
      'Selamat pagi, {s}. Aku percaya kamu bisa melewati hari ini dengan indah.',
      'Pagi, {s}. Semoga harimu penuh hal baik. Aku di sini mendukungmu.',
    ],
    Situasi.siang: ['Kamu sudah berusaha keras, {s}. Aku bangga padamu.'],
    Situasi.berhasil: ['Bangga sekali padamu, {s}! Satu tugas beres.'],
    Situasi.sebagian: [
      'Sudah sebagian, {s}, dan itu tetap berarti. Pelan-pelan saja, aku percaya padamu.'
    ],
    Situasi.belum: [
      'Hari ini belum semuanya selesai, {s}, tapi kamu sudah berusaha. Besok kita coba lagi, ya.'
    ],
    Situasi.selesaiFokus: [
      'Sesi fokus selesai, {s}. Kamu luar biasa! Istirahat dulu ya.'
    ],
    Situasi.hariSempurna: [
      'Semua selesai hari ini, {s}! Kamu luar biasa, aku bangga sekali.'
    ],
    Situasi.cekMalam: ['Malam, {s}. Yuk lihat apa yang sudah kamu capai hari ini.'],
    Situasi.tidur: [
      'Waktunya tidur, {s}. Terima kasih sudah berjuang hari ini. Mimpi indah.'
    ],
    Situasi.istirahat: ['Istirahat dulu, {s}. Jaga dirimu baik-baik.'],
  },
  Gaya.santai: {
    Situasi.pagi: ['Pagi, {s}. Santai aja, kita mulai satu-satu.'],
    Situasi.siang: ['Gas pelan-pelan, {s}. Nggak usah buru-buru.'],
    Situasi.berhasil: ['Mantap, {s}! Satu beres.', 'Nah gitu dong, {s}!'],
    Situasi.sebagian: ['Setengah jalan nih, {s}. Lanjut dikit lagi, yuk.'],
    Situasi.belum: ['Belum kelar semua, {s}? Santai, besok lanjut lagi.'],
    Situasi.selesaiFokus: ['Sesi kelar, {s}! Waktunya ngaso.'],
    Situasi.hariSempurna: ['Semua beres, {s}! Keren banget hari ini.'],
    Situasi.cekMalam: [
      'Malam, {s}. Cek capaian bentar, terus tandai yang udah kelar.'
    ],
    Situasi.tidur: ['Udah waktunya tidur, {s}. Sampai besok!'],
    Situasi.istirahat: ['Ngaso dulu, {s}. Ambil minum, lemesin badan.'],
  },
  Gaya.tenang: {
    Situasi.pagi: [
      'Selamat pagi, {s}. Tarik napas, lalu mulai dari satu hal kecil.'
    ],
    Situasi.siang: ['Fokus pada satu hal saja saat ini, {s}. Itu cukup.'],
    Situasi.berhasil: ['Satu hal selesai, {s}. Lanjutkan dengan tenang.'],
    Situasi.sebagian: [
      'Sebagian sudah selesai, {s}. Lanjutkan dengan kecepatanmu sendiri.'
    ],
    Situasi.belum: [
      'Tidak semuanya harus selesai hari ini, {s}. Istirahat, lalu mulai lagi besok.'
    ],
    Situasi.selesaiFokus: ['Sesi selesai, {s}. Tarik napas dalam dan istirahat.'],
    Situasi.hariSempurna: ['Semua selesai, {s}. Nikmati ketenangan ini.'],
    Situasi.cekMalam: [
      'Malam, {s}. Luangkan waktu sebentar untuk meninjau harimu.'
    ],
    Situasi.tidur: [
      'Waktunya beristirahat, {s}. Lepaskan hari ini dan tidur dengan tenang.'
    ],
    Situasi.istirahat: ['Berhenti sejenak, {s}. Tarik napas dalam tiga kali.'],
  },
};
