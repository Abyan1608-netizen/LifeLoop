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

/// Tambahan kecil di akhir kalimat yang mengikuti gaya dan jenis kelamin.
/// Hanya dipakai gaya Santai dan Cinta; gaya lain kosong.
String _sebutan(Pengaturan p) {
  switch (p.gaya) {
    case Gaya.santai:
      return switch (p.gender) {
        Gender.perempuan => ', sis',
        Gender.laki => ', bro',
        Gender.netral => '',
      };
    case Gaya.cinta:
      return switch (p.gender) {
        Gender.perempuan => ', cantik',
        Gender.laki => ', ganteng',
        Gender.netral => ', sayang',
      };
    default:
      return '';
  }
}

final _acak = Random();

String buatPesan(Pengaturan p, Situasi s) {
  final daftar = pesanGaya[p.gaya]![s]!;
  final teks = daftar[_acak.nextInt(daftar.length)];
  return teks.replaceAll('{s}', sapaan(p)).replaceAll('{g}', _sebutan(p));
}

const pesanGaya = <Gaya, Map<Situasi, List<String>>>{
  Gaya.ramah: {
    Situasi.pagi: [
      'Selamat pagi, {s}! Hari baru, kesempatan baru. Yuk mulai pelan-pelan.',
      'Pagi, {s}! Kamu pasti bisa menjalani hari ini dengan baik.',
      'Semoga harimu menyenangkan, {s}. Mulai dari satu kegiatan kecil dulu ya.',
    ],
    Situasi.siang: [
      'Semangat terus ya, {s}. Satu langkah kecil sudah berarti.',
      'Kamu sudah sejauh ini, {s}. Tarik napas, lanjutkan pelan-pelan.',
      'Jangan lupa minum dan makan ya, {s}. Tubuhmu juga perlu diperhatikan.',
    ],
    Situasi.berhasil: [
      'Hebat, {s}! Satu kegiatan selesai.',
      'Terima kasih sudah berusaha, {s}. Kamu keren!',
      'Bagus sekali, {s}. Usahamu terlihat hari ini.',
    ],
    Situasi.sebagian: [
      'Tidak apa-apa baru sebagian, {s}. Yang penting sudah mulai.',
      'Sebagian sudah selesai, {s}. Itu tetap kemajuan.',
      'Terima kasih sudah mencoba, {s}. Sisanya bisa dilanjutkan nanti.',
    ],
    Situasi.belum: [
      'Hari ini belum semua selesai, {s}, dan itu wajar. Besok kita coba lagi ya.',
      'Tidak apa-apa, {s}. Yang penting kamu tetap mau kembali.',
      'Hari ini cukup sampai sini, {s}. Besok kesempatan baru.',
    ],
    Situasi.selesaiFokus: [
      'Satu sesi fokus selesai, {s}. Hebat! Waktunya istirahat sebentar.',
      'Kerja bagus, {s}! Minum dulu ya.',
      'Kamu berhasil menjaga fokus, {s}. Istirahat yang cukup ya.',
    ],
    Situasi.hariSempurna: [
      'Semua kegiatan hari ini selesai, {s}! Bangga sekali.',
      'Luar biasa, {s}! Hari ini kamu menyelesaikan semuanya.',
      'Selamat, {s}! Semua tercapai hari ini. Nikmati istirahatmu.',
    ],
    Situasi.cekMalam: [
      'Hai {s}, yuk lihat capaian hari ini dan tandai yang sudah selesai.',
      'Sudah malam, {s}. Boleh kita tinjau hari ini sebentar?',
      'Waktunya melihat hasil hari ini, {s}. Apa pun hasilnya, kamu sudah berusaha.',
    ],
    Situasi.tidur: [
      'Waktunya istirahat, {s}. Terima kasih untuk hari ini, tidur yang nyenyak ya.',
      'Saatnya tidur, {s}. Besok kita lanjutkan dengan tenaga baru.',
      'Selamat malam, {s}. Tubuh dan pikiranmu butuh istirahat.',
    ],
    Situasi.istirahat: [
      'Istirahat dulu, {s}. Regangkan badan dan minum air.',
      'Berhenti sejenak ya, {s}. Kamu pantas beristirahat.',
      'Waktunya jeda, {s}. Lemaskan bahu dan matamu.',
    ],
  },
  Gaya.galak: {
    Situasi.pagi: [
      'Bangun, {s}! Hari ini tidak akan beres sendiri. Mulai dari tugas pertama sekarang.',
      'Pagi, {s}. Jangan scroll HP dulu, kerjakan satu hal penting sekarang.',
      'Sudah pagi, {s}. Alasan boleh menunggu, tugas tidak.',
    ],
    Situasi.siang: [
      'Jangan bengong, {s}! Tugas berikutnya tidak akan mengerjakan dirinya sendiri.',
      'Masih ada waktu, {s}. Jangan disia-siakan.',
      'Fokus, {s}. Simpan HP-mu dan kerjakan yang ada di daftar.',
    ],
    Situasi.berhasil: [
      'Bagus, {s}. Satu beres. Jangan berhenti, masih ada yang menunggu.',
      'Nah, begitu. Kerjakan yang berikutnya, {s}.',
      'Satu selesai, {s}. Jangan puas dulu.',
    ],
    Situasi.sebagian: [
      'Baru sebagian, {s}. Selesaikan sisanya, jangan setengah-setengah!',
      'Setengah jalan belum cukup, {s}. Tuntaskan.',
      'Jangan berhenti di tengah, {s}. Lanjutkan sampai selesai.',
    ],
    Situasi.belum: [
      'Masih ada yang belum disentuh, {s}. Besok tidak boleh begini lagi.',
      'Hari ini kurang, {s}. Besok harus lebih baik, tanpa alasan.',
      'Belum selesai, {s}. Jujur pada diri sendiri: apa yang menghalangimu?',
    ],
    Situasi.selesaiFokus: [
      'Sesi selesai, {s}. Istirahat sebentar, lalu kembali fokus.',
      'Bagus, {s}. Istirahat yang singkat, jangan kebablasan.',
      'Satu sesi tuntas, {s}. Siapkan sesi berikutnya.',
    ],
    Situasi.hariSempurna: [
      'Semua beres hari ini, {s}. Pertahankan, jangan kendor besok.',
      'Hari ini tuntas, {s}. Besok standarnya sama.',
      'Bagus, {s}. Ini yang seharusnya kamu lakukan setiap hari.',
    ],
    Situasi.cekMalam: [
      'Sudah malam, {s}. Periksa capaianmu dan tandai yang sudah selesai dengan jujur.',
      'Waktunya evaluasi, {s}. Jangan menipu diri sendiri.',
      'Cek hasil hari ini, {s}. Yang belum selesai, catat penyebabnya.',
    ],
    Situasi.tidur: [
      'Waktunya tidur, {s}. Tidur cukup itu bagian dari disiplin.',
      'Matikan layar, {s}. Besok bangun tepat waktu.',
      'Tidur sekarang, {s}. Besok tidak ada alasan mengantuk.',
    ],
    Situasi.istirahat: [
      'Istirahat, {s}. Berdiri, minum air, lima menit saja.',
      'Jeda dulu, {s}. Jangan lebih lama dari yang dijadwalkan.',
      'Istirahatlah, {s}. Setelah ini kembali bekerja.',
    ],
  },
  Gaya.cinta: {
    Situasi.pagi: [
      'Selamat pagi, {s}. Aku percaya kamu bisa melewati hari ini dengan indah{g}.',
      'Pagi, {s}. Semoga harimu penuh hal baik. Aku di sini mendukungmu{g}.',
      'Bangun dengan senyum ya, {s}. Hari ini milikmu{g}.',
    ],
    Situasi.siang: [
      'Kamu sudah berusaha keras, {s}. Aku bangga padamu{g}.',
      'Jangan lupa makan siang ya, {s}. Aku peduli padamu{g}.',
      'Kamu lebih kuat dari yang kamu kira, {s}{g}.',
    ],
    Situasi.berhasil: [
      'Bangga sekali padamu, {s}! Satu kegiatan beres{g}.',
      'Kamu luar biasa, {s}{g}. Satu lagi selesai.',
      'Terima kasih sudah berusaha, {s}. Aku senang melihatnya{g}.',
    ],
    Situasi.sebagian: [
      'Sudah sebagian, {s}, dan itu tetap berarti. Pelan-pelan saja, aku percaya padamu{g}.',
      'Tidak apa-apa, {s}{g}. Kamu sudah mulai, itu yang terpenting.',
      'Aku lihat usahamu, {s}{g}. Sisanya bisa nanti.',
    ],
    Situasi.belum: [
      'Hari ini belum semuanya selesai, {s}, tapi kamu sudah berusaha. Besok kita coba lagi, ya{g}.',
      'Jangan menyalahkan diri sendiri, {s}{g}. Besok masih ada.',
      'Peluk untukmu, {s}. Hari ini sudah cukup, istirahatlah{g}.',
    ],
    Situasi.selesaiFokus: [
      'Sesi fokus selesai, {s}. Kamu luar biasa! Istirahat dulu ya{g}.',
      'Aku bangga padamu, {s}{g}. Satu sesi tuntas.',
      'Hebat, {s}{g}. Minum dulu, kamu sudah bekerja keras.',
    ],
    Situasi.hariSempurna: [
      'Semua selesai hari ini, {s}! Kamu luar biasa, aku bangga sekali{g}.',
      'Kamu menyelesaikan semuanya, {s}{g}. Aku terharu.',
      'Hari yang sempurna, {s}. Kamu pantas bahagia hari ini{g}.',
    ],
    Situasi.cekMalam: [
      'Malam, {s}. Yuk lihat apa yang sudah kamu capai hari ini{g}.',
      'Mari kita lihat harimu bersama, {s}{g}.',
      'Sebelum tidur, lihat dulu usahamu hari ini, {s}{g}.',
    ],
    Situasi.tidur: [
      'Waktunya tidur, {s}. Terima kasih sudah berjuang hari ini. Mimpi indah{g}.',
      'Selamat malam, {s}. Istirahat yang nyenyak ya{g}.',
      'Tidurlah, {s}. Kamu sudah melakukan yang terbaik hari ini{g}.',
    ],
    Situasi.istirahat: [
      'Istirahat dulu, {s}. Jaga dirimu baik-baik{g}.',
      'Jeda sebentar ya, {s}{g}. Kamu berhak istirahat.',
      'Tarik napas, {s}. Aku di sini bersamamu{g}.',
    ],
  },
  Gaya.santai: {
    Situasi.pagi: [
      'Pagi, {s}{g}. Santai aja, kita mulai satu-satu.',
      'Yuk bangun, {s}{g}. Hari ini asyik kok kalau dijalani pelan-pelan.',
      'Pagi, {s}. Mulai dari yang paling gampang dulu{g}.',
    ],
    Situasi.siang: [
      'Gas pelan-pelan, {s}{g}. Nggak usah buru-buru.',
      'Udah makan belum, {s}? Jangan lupa ngecas energi{g}.',
      'Tetap santai, {s}{g}. Yang penting jalan terus.',
    ],
    Situasi.berhasil: [
      'Mantap, {s}{g}! Satu beres.',
      'Nah gitu dong, {s}{g}!',
      'Keren, {s}! Satu kelar, lanjut santai{g}.',
    ],
    Situasi.sebagian: [
      'Setengah jalan nih, {s}{g}. Lanjut dikit lagi, yuk.',
      'Udah lumayan, {s}{g}. Sisanya nanti juga bisa.',
      'Sebagian kelar, {s}. Nggak apa-apa{g}.',
    ],
    Situasi.belum: [
      'Belum kelar semua, {s}{g}? Santai, besok lanjut lagi.',
      'Hari ini belum rezekinya, {s}{g}. Besok coba lagi.',
      'Nggak apa-apa, {s}{g}. Yang penting jangan nyerah.',
    ],
    Situasi.selesaiFokus: [
      'Sesi kelar, {s}{g}! Waktunya ngaso.',
      'Mantap fokusnya, {s}{g}. Ngaso dulu.',
      'Satu sesi beres, {s}! Ambil minum dulu{g}.',
    ],
    Situasi.hariSempurna: [
      'Semua beres, {s}{g}! Keren banget hari ini.',
      'Gila, kelar semua, {s}{g}! Salut.',
      'Hari ini tuntas, {s}! Waktunya santai beneran{g}.',
    ],
    Situasi.cekMalam: [
      'Malam, {s}{g}. Cek capaian bentar, terus tandai yang udah kelar.',
      'Yuk intip hasil hari ini, {s}{g}.',
      'Waktunya rekap, {s}{g}. Santai aja.',
    ],
    Situasi.tidur: [
      'Udah waktunya tidur, {s}{g}. Sampai besok!',
      'Matiin layar dulu, {s}{g}. Tidur yang enak.',
      'Istirahat, {s}{g}. Besok kita lanjut lagi.',
    ],
    Situasi.istirahat: [
      'Ngaso dulu, {s}{g}. Ambil minum, lemesin badan.',
      'Jeda dulu, {s}{g}. Lihat yang jauh biar mata santai.',
      'Break time, {s}! Jangan buka kerjaan dulu{g}.',
    ],
  },
  Gaya.tenang: {
    Situasi.pagi: [
      'Selamat pagi, {s}. Tarik napas, lalu mulai dari satu hal kecil.',
      'Pagi, {s}. Tidak perlu terburu-buru. Mulailah dengan yang paling penting.',
      'Hari baru, {s}. Jalani satu per satu.',
    ],
    Situasi.siang: [
      'Fokus pada satu hal saja saat ini, {s}. Itu cukup.',
      'Tenang, {s}. Kamu sudah melakukan bagianmu.',
      'Rasakan napasmu sejenak, {s}, lalu lanjutkan.',
    ],
    Situasi.berhasil: [
      'Satu hal selesai, {s}. Lanjutkan dengan tenang.',
      'Bagus, {s}. Biarkan rasa puas itu hadir sebentar.',
      'Selesai satu, {s}. Tidak perlu terburu-buru ke yang berikutnya.',
    ],
    Situasi.sebagian: [
      'Sebagian sudah selesai, {s}. Lanjutkan dengan kecepatanmu sendiri.',
      'Kemajuan kecil tetaplah kemajuan, {s}.',
      'Tidak apa-apa belum tuntas, {s}. Kamu sudah memulai.',
    ],
    Situasi.belum: [
      'Tidak semuanya harus selesai hari ini, {s}. Istirahat, lalu mulai lagi besok.',
      'Terima hari ini apa adanya, {s}. Besok kamu bisa mencoba lagi.',
      'Lepaskan yang belum selesai, {s}. Esok ada ruang untuknya.',
    ],
    Situasi.selesaiFokus: [
      'Sesi selesai, {s}. Tarik napas dalam dan istirahat.',
      'Fokusmu terjaga, {s}. Beri dirimu jeda yang tenang.',
      'Satu sesi usai, {s}. Lepaskan ketegangan di bahumu.',
    ],
    Situasi.hariSempurna: [
      'Semua selesai, {s}. Nikmati ketenangan ini.',
      'Hari ini lengkap, {s}. Syukuri usahamu.',
      'Kamu menuntaskan semuanya, {s}. Beristirahatlah dengan lega.',
    ],
    Situasi.cekMalam: [
      'Malam, {s}. Luangkan waktu sebentar untuk meninjau harimu.',
      'Mari melihat hari ini dengan tenang, {s}, tanpa menghakimi.',
      'Sebelum malam berakhir, {s}, lihat apa yang sudah kamu lakukan.',
    ],
    Situasi.tidur: [
      'Waktunya beristirahat, {s}. Lepaskan hari ini dan tidur dengan tenang.',
      'Malam yang tenang untukmu, {s}. Biarkan pikiranmu beristirahat.',
      'Tarik napas dalam, {s}. Saatnya tidur.',
    ],
    Situasi.istirahat: [
      'Berhenti sejenak, {s}. Tarik napas dalam tiga kali.',
      'Biarkan pikiranmu diam sebentar, {s}.',
      'Tutup mata sebentar, {s}. Rasakan tubuhmu.',
    ],
  },
};
