# Jalankan Admin Web Lokal (tanpa firebase.ps1)

PowerShell kamu memblokir script `.ps1`, jadi gunakan salah satu cara ini:

## 1) Bypass sementara (PowerShell as Admin)
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
npx -y firebase-tools@latest emulators:start --only hosting
```

## 2) Tanpa mengubah policy (pakai cmd)
```powershell
cmd /c "npx -y firebase-tools@latest emulators:start --only hosting"
```

## 3) Pakai Node langsung (jika ada firebase-tools di project)
```powershell
node "functions\node_modules\firebase-tools\lib\bin\firebase.js" emulators:start --only hosting
```

Buka: `http://127.0.0.1:5000`

## Login dari Flutter
1. Deploy fungsi sekali (wajib untuk auto-login dari app):
   `cmd /c "npx -y firebase-tools@latest deploy --only functions"`
2. Di app: **Profil → Admin Dashboard** → browser terbuka langsung ke Dashboard
3. Jika fungsi belum di-deploy, login manual dengan email/password admin yang sama

## Deploy production
```powershell
npx -y firebase-tools@latest deploy --only hosting
```
