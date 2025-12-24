# Fix: Firebase Not Initialized Error

## 🔴 Error yang Muncul

```
[core/no-app] No Firebase App '[DEFAULT]' has been created - call Firebase.initializeApp()
```

## 🔍 Penyebab

Firebase tidak ter-initialize karena:
1. **`google-services.json` belum di-copy** ke `android/app/`
2. **File tidak ada di lokasi yang benar**
3. **Firebase initialization gagal** saat app start

## ✅ Solusi

### 1. Download `google-services.json`

1. Buka Firebase Console: https://console.firebase.google.com/
2. Pilih project: **`justusgroup-46e18`**
3. Settings → Project settings
4. Tab "Your apps" → Klik Android app
5. Download `google-services.json`

### 2. Copy File ke Project

**Lokasi yang BENAR:**
```
frontend/
  android/
    app/
      google-services.json  ← File HARUS di sini!
```

**JANGAN di:**
- ❌ `android/google-services.json` (salah!)
- ❌ `android/app/src/main/google-services.json` (salah!)

### 3. Verifikasi File

Buka file `google-services.json` dan pastikan ada:
```json
{
  "project_info": {
    "project_id": "justusgroup-46e18",  ← Harus sama dengan backend
    ...
  }
}
```

### 4. Restart App

Setelah copy file:
1. **Stop app** (jika sedang running)
2. **Clean build:**
   ```bash
   flutter clean
   flutter pub get
   ```
3. **Run app lagi:**
   ```bash
   flutter run
   ```

### 5. Check Log

Setelah restart, check log harus muncul:
```
✅ Firebase initialized successfully
✅ FCM Service initialized successfully
✅ FCM Token obtained: dK8xYz9AbC3...
```

**BUKAN:**
```
❌ Firebase not setup or error getting FCM token
❌ Using test token: test_device_...
```

## 🐛 Troubleshooting

### Masih error setelah copy file?

1. **Check file location:**
   ```bash
   # Android
   ls android/app/google-services.json
   
   # Harus ada file, bukan "No such file or directory"
   ```

2. **Check build.gradle:**
   
   File: `android/build.gradle`
   ```gradle
   dependencies {
       classpath 'com.google.gms:google-services:4.4.0'
   }
   ```
   
   File: `android/app/build.gradle`
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

3. **Clean dan rebuild:**
   ```bash
   flutter clean
   cd android
   ./gradlew clean
   cd ..
   flutter pub get
   flutter run
   ```

### Token masih test token?

- ✅ Pastikan `google-services.json` sudah di-copy
- ✅ Pastikan file di lokasi yang benar (`android/app/`)
- ✅ Pastikan sudah restart app setelah copy file
- ✅ Check log: harus ada "Firebase initialized successfully"

### Backend menolak token?

- ✅ Pastikan token bukan test token (tidak dimulai dengan `test_`)
- ✅ Token harus panjang (150+ karakter)
- ✅ Token harus dari Firebase SDK, bukan dibuat manual

## 📝 Checklist

- [ ] `google-services.json` sudah di-download dari Firebase Console
- [ ] File sudah di-copy ke `android/app/google-services.json`
- [ ] Project ID di file sama dengan backend (`justusgroup-46e18`)
- [ ] `android/build.gradle` sudah include `com.google.gms:google-services`
- [ ] `android/app/build.gradle` sudah apply plugin `com.google.gms.google-services`
- [ ] Sudah run `flutter clean` dan `flutter pub get`
- [ ] Sudah restart app
- [ ] Log menunjukkan "Firebase initialized successfully"
- [ ] Log menunjukkan "FCM Token obtained" (bukan test token)
- [ ] Token ter-register ke backend (check dengan `php artisan fcm:check-setup`)

## 🔗 File yang Terlibat

- `android/app/google-services.json` - Firebase config untuk Android
- `lib/main.dart` - Firebase initialization
- `lib/services/fcm_service.dart` - FCM Service
- `lib/screens/home_screen.dart` - Register token (sudah di-fix, tidak pakai test token lagi)

## ⚠️ Catatan Penting

1. **JANGAN gunakan test token lagi!**
   - Kode test token sudah dihapus dari `home_screen.dart`
   - Jika Firebase tidak ter-initialize, token tidak akan di-register (ini expected behavior)

2. **Firebase HARUS ter-initialize dulu:**
   - Tanpa `google-services.json`, Firebase tidak bisa initialize
   - Tanpa Firebase, FCM token tidak bisa didapat
   - Tanpa FCM token, backend tidak akan menerima token

3. **Setup Firebase adalah WAJIB:**
   - Tidak bisa skip setup Firebase
   - Tidak bisa pakai test token
   - Harus download dan copy `google-services.json`

