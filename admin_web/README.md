# PAS-X Admin Dashboard (Website)

Panel admin berbasis **website** (HTML, CSS, JavaScript) — bukan bagian dari aplikasi Flutter/Dart. Cocok dibuka di browser desktop/laptop dengan layout sidebar seperti dashboard web pada umumnya.

## Fitur

- Login admin (Firebase Auth — email & password)
- **Kelola Quiz** — daftar, tambah, edit, hapus, kelola soal per level
- **Kelola Pengguna** — daftar, cari, reset progress
- **Analytics** — statistik pengguna, quiz, soal, percobaan quiz

## Menjalankan secara lokal

Firebase Auth membutuhkan origin yang diizinkan. Gunakan Firebase Hosting emulator atau deploy:

```bash
# Dari folder root project
firebase emulators:start --only hosting
```

Atau buka dengan live server **setelah** menambahkan `localhost` di Firebase Console → Authentication → Settings → Authorized domains.

Deploy ke Firebase Hosting:

```bash
firebase deploy --only hosting
```

URL admin (setelah deploy): `https://pas-x-7f799.web.app` (atau domain custom Anda).

## Akun admin

Gunakan akun yang `role: admin` atau `isAdmin: true` di koleksi Firestore `users`, atau email yang terdaftar di `ADMIN_EMAILS` di `js/config.js` (sama dengan aplikasi mobile).

## Aplikasi Flutter

Di halaman **Profil**, akun admin melihat tombol **Admin Dashboard** → membuka website ini di **tab browser baru**.

Login di website memakai **email & password yang sama** (mis. `mazayarpl2025@gmail.com`). Sesi login app dan website terpisah; setelah login sekali di browser, biasanya tetap masuk sampai logout.
