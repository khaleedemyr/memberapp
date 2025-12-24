# Cara Download Firebase Setup Files

## 📱 Untuk Android: `google-services.json`

### Langkah-langkah:

1. **Buka Firebase Console**
   - Kunjungi: https://console.firebase.google.com/
   - Login dengan akun Google Anda

2. **Pilih Project**
   - Pilih project: **`justusgroup-46e18`**
   - (Pastikan project ID sama dengan backend)

3. **Buka Project Settings**
   - Klik **Settings** (ikon gear ⚙️) di kiri atas
   - Pilih **"Project settings"**

4. **Buka Tab "Your apps"**
   - Scroll ke bawah, cari bagian **"Your apps"**
   - Jika sudah ada Android app, klik ikon Android 🟢
   - Jika belum ada, klik **"Add app"** → Pilih **Android** 🟢

5. **Download `google-services.json`**
   - Jika sudah ada Android app:
     - Scroll ke bagian **"Download the latest config file"**
     - Klik **"Download google-services.json"**
   - Jika baru membuat Android app:
     - Isi **Android package name** (contoh: `com.justusgroup.memberapp`)
     - Klik **"Register app"**
     - Download `google-services.json` yang muncul

6. **Copy File ke Project**
   - Copy file `google-services.json` yang di-download
   - Paste ke folder: `android/app/google-services.json`
   - **PENTING:** File harus ada di `android/app/`, bukan di `android/`

### Lokasi File:
```
frontend/
  android/
    app/
      google-services.json  ← File harus di sini
```

---

## 🍎 Untuk iOS: `GoogleService-Info.plist`

### Langkah-langkah:

1. **Buka Firebase Console**
   - Kunjungi: https://console.firebase.google.com/
   - Login dengan akun Google Anda

2. **Pilih Project**
   - Pilih project: **`justusgroup-46e18`**

3. **Buka Project Settings**
   - Klik **Settings** (ikon gear ⚙️) di kiri atas
   - Pilih **"Project settings"**

4. **Buka Tab "Your apps"**
   - Scroll ke bawah, cari bagian **"Your apps"**
   - Jika sudah ada iOS app, klik ikon iOS 🍎
   - Jika belum ada, klik **"Add app"** → Pilih **iOS** 🍎

5. **Download `GoogleService-Info.plist`**
   - Jika sudah ada iOS app:
     - Scroll ke bagian **"Download the latest config file"**
     - Klik **"Download GoogleService-Info.plist"**
   - Jika baru membuat iOS app:
     - Isi **iOS bundle ID** (contoh: `com.justusgroup.memberapp`)
     - Klik **"Register app"**
     - Download `GoogleService-Info.plist` yang muncul

6. **Copy File ke Project**
   - Copy file `GoogleService-Info.plist` yang di-download
   - Paste ke folder: `ios/Runner/GoogleService-Info.plist`
   - **PENTING:** File harus ada di `ios/Runner/`, bukan di `ios/`

### Lokasi File:
```
frontend/
  ios/
    Runner/
      GoogleService-Info.plist  ← File harus di sini
```

---

## 🔍 Cara Cek Project ID

### Di Firebase Console:
1. Buka **Project Settings**
2. Di bagian **"General"**, lihat **"Project ID"**
3. Harus sama dengan: **`justusgroup-46e18`**

### Di Backend `.env`:
```env
FCM_PROJECT_ID=justusgroup-46e18
```

### Di `google-services.json` (Android):
```json
{
  "project_info": {
    "project_id": "justusgroup-46e18",  ← Harus sama
    ...
  }
}
```

### Di `GoogleService-Info.plist` (iOS):
```xml
<key>PROJECT_ID</key>
<string>justusgroup-46e18</string>  ← Harus sama
```

---

## ✅ Checklist Setup

### Android:
- [ ] `google-services.json` sudah di-download dari Firebase Console
- [ ] File sudah di-copy ke `android/app/google-services.json`
- [ ] `android/build.gradle` sudah include `com.google.gms:google-services`
- [ ] `android/app/build.gradle` sudah apply plugin `com.google.gms.google-services`
- [ ] Project ID di file sama dengan backend

### iOS:
- [ ] `GoogleService-Info.plist` sudah di-download dari Firebase Console
- [ ] File sudah di-copy ke `ios/Runner/GoogleService-Info.plist`
- [ ] `ios/Runner/Info.plist` sudah ada permission `UIBackgroundModes` dengan `remote-notification`
- [ ] Project ID di file sama dengan backend

---

## 🐛 Troubleshooting

### File tidak ditemukan:
- ✅ Pastikan file ada di lokasi yang benar
- ✅ Android: `android/app/google-services.json`
- ✅ iOS: `ios/Runner/GoogleService-Info.plist`

### Project ID tidak sama:
- ✅ Pastikan download file dari project yang benar (`justusgroup-46e18`)
- ✅ Check project ID di Firebase Console
- ✅ Check project ID di backend `.env`

### App tidak bisa connect ke Firebase:
- ✅ Pastikan file sudah di-copy dengan benar
- ✅ Restart app setelah copy file
- ✅ Run `flutter clean` dan `flutter pub get`

---

## 📝 Catatan Penting

1. **Jangan commit file ke Git jika sensitif:**
   - File `google-services.json` dan `GoogleService-Info.plist` biasanya aman untuk di-commit
   - Tapi jika project private, bisa tambahkan ke `.gitignore`

2. **Project ID harus sama:**
   - Mobile app dan backend harus pakai Firebase project yang sama
   - Project ID: `justusgroup-46e18`

3. **Package Name / Bundle ID:**
   - Android: Package name harus sesuai dengan `android/app/build.gradle`
   - iOS: Bundle ID harus sesuai dengan `ios/Runner.xcodeproj/project.pbxproj`

---

## 🔗 Link Penting

- Firebase Console: https://console.firebase.google.com/
- Project: https://console.firebase.google.com/project/justusgroup-46e18
- Project Settings: https://console.firebase.google.com/project/justusgroup-46e18/settings/general

