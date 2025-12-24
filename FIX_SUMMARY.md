# Fix Summary: Firebase & FCM Token Registration

## ✅ Yang Sudah Diperbaiki

### 1. Kode Test Token Dihapus
- ✅ Hapus kode test token di `home_screen.dart`
- ✅ Sekarang menggunakan `FCMService.registerToken()` saja
- ✅ Tidak akan kirim test token ke backend lagi

### 2. FCM Service Update
- ✅ FCM Service sekarang check initialization sebelum register token
- ✅ Jika Firebase tidak ter-initialize, tidak akan mencoba register token
- ✅ Log akan menunjukkan pesan yang jelas

### 3. Firebase Gradle Configuration Fix
- ✅ Fix `android/app/build.gradle.kts` - hapus `apply false` dari google-services plugin
- ✅ Tambah plugin di `settings.gradle.kts`
- ✅ Plugin sekarang akan di-apply dengan benar

## 🔧 File yang Diubah

1. `lib/screens/home_screen.dart`
   - Hapus kode test token
   - Gunakan `FCMService.registerToken()` saja

2. `lib/services/fcm_service.dart`
   - Tambah check initialization sebelum register token
   - Log pesan yang jelas jika Firebase tidak ter-initialize

3. `android/app/build.gradle.kts`
   - Fix: `id("com.google.gms.google-services")` (hapus `apply false`)

4. `android/settings.gradle.kts`
   - Tambah: `id("com.google.gms.google-services") version "4.4.4" apply false`

## 📋 Langkah Selanjutnya

### 1. Clean dan Rebuild

```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### 2. Check Log

Setelah rebuild, log harus menunjukkan:
```
✅ Firebase initialized successfully
✅ FCM Service initialized successfully
✅ FCM Token obtained: dK8xYz9AbC3... (bukan test token)
✅ FCM token registered successfully to backend
```

**BUKAN:**
```
❌ Firebase initialization failed
❌ FCM Messaging not initialized
❌ Using test token
```

### 3. Verifikasi di Backend

```bash
php artisan fcm:check-setup
```

Harus menunjukkan:
- Valid FCM tokens (bukan test token)
- Token terdaftar untuk member yang login

## 🐛 Jika Masih Error

### Error: "Failed to load FirebaseOptions"

1. **Check `google-services.json`:**
   ```bash
   ls android/app/google-services.json
   # Harus ada file
   ```

2. **Check `build.gradle.kts`:**
   ```bash
   # Harus ada:
   grep "google-services" android/app/build.gradle.kts
   # Output: id("com.google.gms.google-services")
   ```

3. **Clean rebuild:**
   ```bash
   flutter clean
   cd android && ./gradlew clean && cd ..
   flutter pub get
   flutter run
   ```

### Token Masih Tidak Tersimpan

1. **Check Firebase initialization:**
   - Log harus menunjukkan "Firebase initialized successfully"
   - Jika tidak, check `google-services.json` dan `build.gradle.kts`

2. **Check FCM Service:**
   - Log harus menunjukkan "FCM Service initialized successfully"
   - Log harus menunjukkan "FCM Token obtained" (bukan test token)

3. **Check Backend:**
   - Pastikan backend sudah setup dengan benar
   - Check log: `storage/logs/laravel.log`

## ✅ Checklist Final

- [ ] `google-services.json` ada di `android/app/`
- [ ] `android/app/build.gradle.kts` sudah include `id("com.google.gms.google-services")` (tanpa `apply false`)
- [ ] `android/settings.gradle.kts` sudah include plugin
- [ ] Sudah run `flutter clean` dan `./gradlew clean`
- [ ] Sudah rebuild app
- [ ] Log menunjukkan "Firebase initialized successfully"
- [ ] Log menunjukkan "FCM Token obtained" (bukan test token)
- [ ] Token ter-register ke backend (check dengan `php artisan fcm:check-setup`)

## 📝 Catatan Penting

1. **JANGAN gunakan test token lagi!**
   - Kode test token sudah dihapus
   - Jika Firebase tidak ter-initialize, token tidak akan di-register (ini expected)

2. **Firebase HARUS ter-initialize:**
   - Tanpa Firebase, FCM token tidak bisa didapat
   - Setup Firebase adalah WAJIB untuk push notification

3. **Clean build wajib:**
   - Setelah update `build.gradle.kts`, selalu clean build
   - `flutter clean` + `./gradlew clean` + rebuild

