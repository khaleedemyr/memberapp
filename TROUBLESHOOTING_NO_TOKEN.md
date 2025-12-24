# Troubleshooting: Token Tidak Ter-Register

## 🔴 Masalah

Output `php artisan fcm:check-setup` menunjukkan:
```
Total active tokens: 0
Valid FCM tokens: 0
Members with tokens: 0
No active device tokens found!
```

## 🔍 Kemungkinan Penyebab

1. **Firebase belum ter-initialize** - App masih error saat initialize Firebase
2. **User belum login** - Token hanya ter-register setelah login
3. **FCM Service belum ter-initialize** - Firebase gagal, jadi FCM Service tidak bisa initialize
4. **App belum di-rebuild** - Perubahan `build.gradle.kts` belum di-apply

## ✅ Langkah Troubleshooting

### 1. Check Log di Mobile App

Saat app start, check log harus menunjukkan:

**✅ BERHASIL:**
```
Firebase initialized successfully
FCM Service initialized successfully
FCM Token obtained: dK8xYz9AbC3...
```

**❌ GAGAL:**
```
Firebase initialization failed: ...
FCM Messaging not initialized
FCM Service not initialized
```

### 2. Check Firebase Initialization

**Jika masih error "Failed to load FirebaseOptions":**

1. **Verifikasi `google-services.json`:**
   ```bash
   # Check file ada
   ls android/app/google-services.json
   
   # Check isi file (harus ada project_id)
   cat android/app/google-services.json | grep project_id
   # Output harus: "project_id": "justusgroup-46e18"
   ```

2. **Verifikasi `build.gradle.kts`:**
   ```bash
   # Check plugin sudah di-apply
   grep "google-services" android/app/build.gradle.kts
   # Harus muncul: id("com.google.gms.google-services")
   # TIDAK boleh ada: apply false
   ```

3. **Clean dan rebuild:**
   ```bash
   cd android
   ./gradlew clean
   cd ..
   flutter clean
   flutter pub get
   flutter run
   ```

### 3. Check Token Registration Setelah Login

**Setelah login, check log harus menunjukkan:**

**✅ BERHASIL:**
```
FCM token registered successfully to backend
```

**❌ GAGAL:**
```
FCM Service not initialized. Firebase may not be setup correctly.
User not logged in, skipping token registration
No auth token available, skipping token registration
```

### 4. Test Manual Token Registration

Jika Firebase sudah ter-initialize tapi token belum ter-register:

1. **Login ke app**
2. **Check log** - harus ada "FCM token registered successfully"
3. **Check backend:**
   ```bash
   php artisan fcm:check-setup
   ```

### 5. Check Backend Log

Check log backend untuk error:
```bash
tail -f storage/logs/laravel.log | grep -i "device.*token\|fcm\|register"
```

## 🔧 Fix Berdasarkan Error

### Error: "Firebase initialization failed"

**Solusi:**
1. Pastikan `google-services.json` ada di `android/app/`
2. Pastikan `build.gradle.kts` sudah benar (tidak ada `apply false`)
3. Clean rebuild:
   ```bash
   flutter clean
   cd android && ./gradlew clean && cd ..
   flutter pub get
   flutter run
   ```

### Error: "FCM Service not initialized"

**Solusi:**
- Firebase harus ter-initialize dulu
- Fix Firebase initialization error dulu
- Setelah Firebase berhasil, FCM Service akan otomatis initialize

### Error: "User not logged in"

**Solusi:**
- Login ke app dulu
- Token hanya ter-register setelah login berhasil
- Check di `login_screen.dart` - harus ada `FCMService.registerToken()`

### Token Masih Tidak Ter-Register

**Check:**
1. ✅ Firebase sudah ter-initialize?
2. ✅ User sudah login?
3. ✅ FCM Service sudah ter-initialize?
4. ✅ Log menunjukkan "FCM token registered successfully"?
5. ✅ Backend tidak reject token (check log backend)?

## 📋 Checklist Debugging

- [ ] `google-services.json` ada di `android/app/`
- [ ] `build.gradle.kts` sudah benar (tidak ada `apply false`)
- [ ] Sudah clean rebuild (`flutter clean` + `./gradlew clean`)
- [ ] Log menunjukkan "Firebase initialized successfully"
- [ ] Log menunjukkan "FCM Service initialized successfully"
- [ ] Log menunjukkan "FCM Token obtained" (bukan test token)
- [ ] User sudah login ke app
- [ ] Log menunjukkan "FCM token registered successfully"
- [ ] Backend log tidak menunjukkan error
- [ ] `php artisan fcm:check-setup` menunjukkan token terdaftar

## 🧪 Test Step by Step

### Step 1: Test Firebase Initialization

1. **Run app:**
   ```bash
   flutter run
   ```

2. **Check log** - harus ada:
   ```
   Firebase initialized successfully
   ```

3. **Jika error**, fix Firebase configuration dulu

### Step 2: Test FCM Service

1. **Setelah Firebase berhasil**, check log harus ada:
   ```
   FCM Service initialized successfully
   FCM Token obtained: ...
   ```

2. **Jika tidak ada**, check Firebase initialization

### Step 3: Test Login & Token Registration

1. **Login ke app**
2. **Check log** harus ada:
   ```
   FCM token registered successfully to backend
   ```

3. **Check backend:**
   ```bash
   php artisan fcm:check-setup
   ```

### Step 4: Verify Token di Database

```bash
# Check langsung di database
php artisan tinker
>>> \App\Models\MemberAppsDeviceToken::where('is_active', true)->count()
# Harus > 0 jika ada token terdaftar
```

## 🔗 File yang Perlu Di-Check

1. **Mobile App:**
   - `android/app/google-services.json` - Firebase config
   - `android/app/build.gradle.kts` - Gradle config
   - `lib/main.dart` - Firebase initialization
   - `lib/services/fcm_service.dart` - FCM Service
   - `lib/screens/login_screen.dart` - Register token setelah login

2. **Backend:**
   - `app/Http/Controllers/Mobile/Member/DeviceTokenController.php` - API endpoint
   - `storage/logs/laravel.log` - Error log

## ⚠️ Catatan Penting

1. **Token hanya ter-register setelah login:**
   - FCM Service akan register token saat `FCMService.registerToken()` dipanggil
   - Dipanggil di `login_screen.dart` setelah login berhasil

2. **Firebase HARUS ter-initialize:**
   - Tanpa Firebase, FCM token tidak bisa didapat
   - Tanpa FCM token, backend tidak akan menerima token

3. **Clean rebuild wajib:**
   - Setelah update `build.gradle.kts`, selalu clean rebuild
   - `flutter clean` + `./gradlew clean` + rebuild

## 📞 Next Steps

Jika setelah semua langkah di atas token masih tidak ter-register:

1. **Check log mobile app** - copy semua log yang relevan
2. **Check log backend** - `storage/logs/laravel.log`
3. **Check database** - apakah ada record di `member_apps_device_tokens`?
4. **Test manual** - coba register token via API langsung

