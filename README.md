# LifeLoop

Aplikasi Android untuk belajar (ringkas, kartu hafalan, kuis dengan AI) dan mengatur jadwal hidup dari bangun sampai tidur, lengkap dengan timer Pomodoro, capaian harian, dan semangat sesuai gaya pilihanmu.

## Status

Sudah ada: Masuk dan Daftar (email dan Google), Hari Ini, Jadwal (bangun sampai tidur), Belajar (materi, ringkasan dan kartu hafalan dengan AI, ulasan berjarak), Capaian (Berhasil, Sebagian, Belum, Dilewati, streak, lencana), timer Pomodoro, kejutan perayaan, pesan semangat sesuai gaya, pengingat di HP, Profil dengan semua pengaturan, dan dua tema warna.
Belum ada: kuis pilihan ganda (baru kartu hafalan), pengingat yang bisa diatur per kegiatan, mode gelap.

## Persiapan satu kali

### 1. Supabase
1. Buat proyek di supabase.com.
2. SQL Editor, New query, tempel isi `supabase/schema.sql`, Run. Ini membuat semua tabel dan aturan keamanannya.
3. Authentication, Providers: Email aktif. Untuk percobaan, matikan "Confirm email" supaya daftar langsung masuk.
4. Project Settings, API: catat Project URL dan anon key.

### 2. AI (ringkasan dan kartu hafalan)
Kunci Claude disimpan di server Supabase, bukan di aplikasi:
```bash
npm install -g supabase            # alat perintah Supabase
supabase login
supabase link --project-ref xxxx   # xxxx = bagian depan Project URL
supabase secrets set ANTHROPIC_API_KEY=sk-ant-...
supabase functions deploy ringkas
```

### 3. Android
```bash
flutter create . --platforms=android   # membuat folder android/ (lib/ tidak ditimpa)
flutter pub get
```
Lalu tiga penyesuaian untuk pengingat dan login Google:

a) `android/app/build.gradle` (atau `build.gradle.kts`): di `compileOptions` tambahkan `coreLibraryDesugaringEnabled true` (di `.kts`: `isCoreLibraryDesugaringEnabled = true`), dan di `dependencies` tambahkan `coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'` (di `.kts`: `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")`).

b) `android/app/src/main/AndroidManifest.xml`, sebelum `<application>`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```
dan di dalam `<application>`:
```xml
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
  <intent-filter>
    <action android:name="android.intent.action.BOOT_COMPLETED"/>
  </intent-filter>
</receiver>
```

c) Login Google (boleh dilewati dulu): di `<activity>` tambahkan
```xml
<intent-filter>
  <action android:name="android.intent.action.VIEW"/>
  <category android:name="android.intent.category.DEFAULT"/>
  <category android:name="android.intent.category.BROWSABLE"/>
  <data android:scheme="io.supabase.lifeloop" android:host="login-callback"/>
</intent-filter>
```
Di Supabase, Authentication, URL Configuration, tambahkan `io.supabase.lifeloop://login-callback/` ke Redirect URLs, lalu aktifkan provider Google.

## Menjalankan

```bash
flutter test
flutter run \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=kunci-anon
```
Tanpa kedua kunci itu aplikasi hanya menampilkan petunjuk. Pakai anon key saja; jangan pernah memakai service role key di aplikasi atau meng-commit kunci.

Catatan: kode ini ditulis tanpa bisa dikompilasi, jadi bila ada galat, kirim teksnya agar diperbaiki.

## Membagikan ke pelanggan (file APK)

Izin INTERNET wajib ada di `AndroidManifest.xml` (di mode debug sudah otomatis, di versi rilis tidak). Lalu:

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=kunci-publishable
```
Hasilnya: `build/app/outputs/flutter-apk/app-release.apk`. Unggah ke Google Drive atau kirim lewat WhatsApp. Pelanggan membuka file itu di HP Android dan mengizinkan "pasang dari sumber tidak dikenal". Untuk Google Play nanti dibutuhkan penandatanganan rilis dan akun pengembang.

## Struktur

- `lib/theme/` palet warna dan tema
- `lib/services/` Supabase (auth, data), pengingat, pengaturan
- `lib/logic/` pesan semangat, lencana, streak
- `lib/models/` model data
- `supabase/` skema database dan fungsi AI
- `lib/screens/` layar
- `lib/widgets/` kotak judul, menu bawah, kolom isian
- `test/` tes kontras warna
