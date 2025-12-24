# FCM Implementation - Mobile App

## ✅ Yang Sudah Diimplementasikan

### 1. FCM Service (`lib/services/fcm_service.dart`)
- ✅ Initialize FCM saat app start
- ✅ Request permission untuk push notification (iOS)
- ✅ Get FCM token dari Firebase SDK
- ✅ Register token ke backend setelah login
- ✅ Unregister token saat logout
- ✅ Handle token refresh otomatis
- ✅ Handle foreground messages
- ✅ Handle background messages
- ✅ Handle notification yang membuka app

### 2. Main App (`lib/main.dart`)
- ✅ Initialize Firebase saat app start
- ✅ Setup background message handler
- ✅ Initialize FCM Service

### 3. Login Screen (`lib/screens/login_screen.dart`)
- ✅ Register FCM token setelah login berhasil

### 4. Settings Screen (`lib/screens/settings_screen.dart`)
- ✅ Unregister FCM token saat logout

### 5. Dependencies (`pubspec.yaml`)
- ✅ `firebase_core: ^3.6.0`
- ✅ `firebase_messaging: ^15.1.3`
- ✅ `device_info_plus: ^10.1.0` (untuk device ID)
- ✅ `package_info_plus: ^8.0.0` (untuk app version)

## 📋 Setup yang Perlu Dilakukan

### 1. Install Dependencies

```bash
cd frontend
flutter pub get
```

### 2. Setup Firebase di Mobile App

#### Android:
1. Download `google-services.json` dari Firebase Console
2. Copy ke `android/app/google-services.json`
3. Pastikan `android/build.gradle` sudah include:
   ```gradle
   dependencies {
       classpath 'com.google.gms:google-services:4.4.0'
   }
   ```
4. Pastikan `android/app/build.gradle` sudah include:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

#### iOS:
1. Download `GoogleService-Info.plist` dari Firebase Console
2. Copy ke `ios/Runner/GoogleService-Info.plist`
3. Pastikan `ios/Runner/Info.plist` sudah ada permission:
   ```xml
   <key>UIBackgroundModes</key>
   <array>
       <string>remote-notification</string>
   </array>
   ```

### 3. Pastikan Firebase Project ID Sama

Firebase project ID harus sama antara:
- Mobile app (`google-services.json` / `GoogleService-Info.plist`)
- Backend (`.env` file: `FCM_PROJECT_ID`)

Project ID: `justusgroup-46e18`

### 4. Test

1. **Run app:**
   ```bash
   flutter run
   ```

2. **Login ke app** - Token akan otomatis ter-register

3. **Test dari backend:**
   ```bash
   php artisan fcm:test --member_id=1
   ```

4. **Check token di backend:**
   ```bash
   php artisan fcm:check-setup
   ```

## 🔍 Cara Kerja

### Flow Token Registration:

1. **App Start:**
   - Firebase di-initialize
   - FCM Service di-initialize
   - Request permission (iOS)
   - Get FCM token dari Firebase SDK
   - Token disimpan di `_currentToken`

2. **Setelah Login:**
   - `FCMService.registerToken()` dipanggil
   - Token dikirim ke backend via API: `POST /api/mobile/device-token/register`
   - Backend menyimpan token di database

3. **Token Refresh:**
   - Firebase otomatis refresh token jika diperlukan
   - `onTokenRefresh` listener akan trigger
   - Token baru otomatis di-register ke backend

4. **Saat Logout:**
   - `FCMService.unregisterToken()` dipanggil
   - Token di-unregister dari backend via API: `POST /api/mobile/device-token/unregister`
   - Token dihapus dari local storage

### Flow Notifikasi:

1. **Foreground (App terbuka):**
   - `FirebaseMessaging.onMessage` listener akan trigger
   - Bisa tampilkan local notification jika perlu

2. **Background (App di background):**
   - `FirebaseMessaging.onMessageOpenedApp` listener akan trigger
   - Bisa handle navigation berdasarkan data notifikasi

3. **Terminated (App ditutup):**
   - `FirebaseMessaging.getInitialMessage()` akan return message
   - Bisa handle navigation saat app dibuka dari notifikasi

## 🐛 Troubleshooting

### Token tidak ter-register:
- ✅ Pastikan user sudah login
- ✅ Pastikan Firebase sudah di-initialize dengan benar
- ✅ Check log: `print('FCM Token obtained: ...')`
- ✅ Check backend log: `storage/logs/laravel.log`

### Notifikasi tidak muncul:
- ✅ Pastikan permission sudah granted (khusus iOS)
- ✅ Pastikan token sudah ter-register di backend
- ✅ Pastikan `allow_notification = true` di database
- ✅ Pastikan Firebase project ID sama antara app dan backend

### Error "Invalid FCM token format":
- ✅ Pastikan menggunakan token dari Firebase SDK, bukan test token
- ✅ Token harus panjang (150+ karakter)
- ✅ Token tidak boleh dimulai dengan `test_`

## 📝 Catatan Penting

1. **Token FCM hanya valid jika:**
   - Dari Firebase SDK (`FirebaseMessaging.instance.getToken()`)
   - Bukan test/dummy token
   - Panjang minimal 50 karakter

2. **Permission iOS:**
   - Wajib request permission untuk iOS
   - Tanpa permission, token tidak akan didapat

3. **Token Refresh:**
   - Token bisa refresh otomatis
   - App akan otomatis register token baru ke backend

4. **Background Handler:**
   - `firebaseMessagingBackgroundHandler` harus top-level function
   - Tidak bisa di dalam class

## 🔗 File yang Terlibat

- `lib/services/fcm_service.dart` - FCM Service
- `lib/main.dart` - Initialize Firebase & FCM
- `lib/screens/login_screen.dart` - Register token setelah login
- `lib/screens/settings_screen.dart` - Unregister token saat logout
- `lib/services/api_service.dart` - API untuk register/unregister token
- `pubspec.yaml` - Dependencies

## ✅ Checklist Setup

- [ ] Dependencies sudah di-install (`flutter pub get`)
- [ ] `google-services.json` sudah di-copy ke `android/app/`
- [ ] `GoogleService-Info.plist` sudah di-copy ke `ios/Runner/`
- [ ] Firebase project ID sama dengan backend
- [ ] Permission sudah di-request (iOS)
- [ ] Test login dan check token ter-register
- [ ] Test kirim notifikasi dari backend
- [ ] Test notifikasi muncul di app

