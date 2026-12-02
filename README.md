# LifeLoop

Aplikasi Android untuk belajar (ringkas, kartu hafalan, kuis dengan AI) dan mengatur jadwal hidup dari bangun sampai tidur, lengkap dengan timer Pomodoro, capaian harian, dan semangat sesuai gaya pilihanmu.

## Status

Sudah ada: kerangka aplikasi, dua tema warna (pink-hijau dan biru-mint), layar Masuk, Daftar, Hari Ini (contoh), Profil (pilihan warna dan Keluar), menu bawah, dan tes kontras warna.
Belum: Belajar, Jadwal, Capaian, Pomodoro, kejutan, notifikasi, pengaturan gaya semangat.

## Menjalankan di Mac (pertama kali)

Folder `android/` belum ada karena dibuat oleh Flutter. Jalankan dari folder proyek ini:

```bash
flutter create . --platforms=android   # membuat folder android/ (file lib/ tidak ditimpa)
flutter pub get                         # mengunduh paket di pubspec.yaml
flutter test                            # tes kontras warna
flutter run                             # jalankan di HP atau emulator (mode demo)
```

Catatan: kode ini ditulis tanpa bisa dikompilasi, jadi bila `flutter run` menampilkan galat, kirim teks galatnya agar diperbaiki.

## Menghubungkan Supabase

Tanpa kunci, aplikasi berjalan dalam mode demo (semua login dianggap berhasil). Untuk memakai Supabase, ambil Project URL dan anon key di Supabase (Project Settings, API), lalu:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=kunci-anon-publik
```

Jangan menulis kunci di dalam kode atau meng-commit-nya. Jangan pernah memakai service role key di aplikasi.

## Struktur

- `lib/theme/` palet warna dan tema
- `lib/services/auth_service.dart` masuk, daftar, keluar
- `lib/screens/` layar
- `lib/widgets/` kotak judul, menu bawah, kolom isian
- `test/` tes kontras warna
