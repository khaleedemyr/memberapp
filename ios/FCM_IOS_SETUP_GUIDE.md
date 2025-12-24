# Panduan Setup Firebase Cloud Messaging (FCM) untuk iOS

Panduan lengkap untuk mengkonfigurasi push notification FCM di aplikasi iOS.

## Status Setup Saat Ini

✅ **Sudah dikonfigurasi:**
- Firebase Core sudah di-initialize di `main.dart`
- `GoogleService-Info.plist` sudah ada di `ios/Runner/`
- `AppDelegate.swift` sudah dikonfigurasi untuk Firebase dan APNs
- `Info.plist` sudah memiliki `UIBackgroundModes` dengan `remote-notification`
- FCM Service sudah support iOS di `lib/services/fcm_service.dart`

❌ **Perlu dikonfigurasi:**
- APNs Authentication Key atau Certificate di Apple Developer
- Upload APNs key/certificate ke Firebase Console
- Enable Push Notifications capability di Xcode
- Setup APNs di Firebase Console

---

## Langkah 1: Setup Apple Push Notification Service (APNs)

### Opsi A: Menggunakan APNs Authentication Key (Recommended)

**1.1. Buat APNs Authentication Key di Apple Developer**

1. Login ke [Apple Developer Portal](https://developer.apple.com/account/)
2. Pilih **Certificates, Identifiers & Profiles**
3. Di sidebar kiri, pilih **Keys**
4. Klik tombol **+** untuk membuat key baru
5. Isi **Key Name**: `FCM APNs Key` (atau nama lain)
6. Centang **Apple Push Notifications service (APNs)**
7. Klik **Continue** → **Register**
8. **Download** file `.p8` (hanya bisa didownload sekali!)
9. **Catat Key ID** (contoh: `ABC123XYZ`)
10. **Catat Team ID** (bisa dilihat di bagian kanan atas Apple Developer Portal)

**1.2. Upload APNs Key ke Firebase Console**

1. Buka [Firebase Console](https://console.firebase.google.com/)
2. Pilih project **justusgroup-46e18**
3. Klik ikon **Settings (⚙️)** → **Project settings**
4. Pilih tab **Cloud Messaging**
5. Scroll ke bagian **Apple app configuration**
6. Klik **Upload** di bagian **APNs Authentication Key**
7. Upload file `.p8` yang sudah didownload
8. Masukkan **Key ID** (dari langkah 1.1)
9. Masukkan **Team ID** (dari langkah 1.1)
10. Klik **Upload**

### Opsi B: Menggunakan APNs Certificate (Alternatif)

Jika lebih suka menggunakan certificate:

**1.1. Buat APNs Certificate di Apple Developer**

1. Login ke [Apple Developer Portal](https://developer.apple.com/account/)
2. Pilih **Certificates, Identifiers & Profiles**
3. Di sidebar kiri, pilih **Certificates**
4. Klik tombol **+** untuk membuat certificate baru
5. Pilih **Apple Push Notification service SSL (Sandbox & Production)**
6. Pilih **App ID** yang sesuai (contoh: `com.ymsoft.member.frontend`)
7. Ikuti instruksi untuk membuat Certificate Signing Request (CSR):
   - Buka **Keychain Access** di Mac
   - Pilih **Keychain Access** → **Certificate Assistant** → **Request a Certificate From a Certificate Authority**
   - Isi email dan nama, pilih **Save to disk**
8. Upload CSR file ke Apple Developer Portal
9. Download certificate (file `.cer`)
10. Double-click file `.cer` untuk install ke Keychain
11. Di Keychain Access, export certificate sebagai `.p12`:
    - Klik kanan certificate → **Export**
    - Pilih format **Personal Information Exchange (.p12)**
    - Masukkan password (catat password ini!)

**1.2. Upload APNs Certificate ke Firebase Console**

1. Buka [Firebase Console](https://console.firebase.google.com/)
2. Pilih project **justusgroup-46e18**
3. Klik ikon **Settings (⚙️)** → **Project settings**
4. Pilih tab **Cloud Messaging**
5. Scroll ke bagian **Apple app configuration**
6. Klik **Upload** di bagian **APNs Certificates**
7. Upload file `.p12` yang sudah diexport
8. Masukkan password yang digunakan saat export

---

## Langkah 2: Verifikasi Bundle ID di Firebase

1. Buka [Firebase Console](https://console.firebase.google.com/)
2. Pilih project **justusgroup-46e18**
3. Klik ikon **Settings (⚙️)** → **Project settings**
4. Scroll ke bagian **Your apps**
5. Pastikan ada iOS app dengan Bundle ID: `com.ymsoft.member.frontend`
6. Jika belum ada, klik **Add app** → **iOS**:
   - Masukkan Bundle ID: `com.ymsoft.member.frontend`
   - App nickname: `Justus Group Member App iOS`
   - App Store ID: (opsional, bisa dikosongkan)
   - Klik **Register app**
   - Download `GoogleService-Info.plist` (jika belum ada)
   - Pastikan file sudah di-copy ke `ios/Runner/GoogleService-Info.plist`

---

## Langkah 3: Setup di Xcode

### 3.1. Enable Push Notifications Capability

1. Buka project di Xcode:
   ```bash
   cd D:\Gawean\web\frontend
   open ios/Runner.xcworkspace
   ```
   **PENTING:** Buka `.xcworkspace`, bukan `.xcodeproj`!

2. Di Xcode, pilih **Runner** target di sidebar kiri
3. Pilih tab **Signing & Capabilities**
4. Klik **+ Capability**
5. Cari dan tambahkan **Push Notifications**
6. Pastikan **Background Modes** juga sudah ada:
   - Jika belum ada, tambahkan **Background Modes**
   - Centang **Remote notifications**

### 3.2. Verifikasi Signing & Capabilities

Pastikan:
- ✅ **Team** sudah dipilih (Apple Developer Team)
- ✅ **Bundle Identifier** = `com.ymsoft.member.frontend`
- ✅ **Push Notifications** capability sudah ditambahkan
- ✅ **Background Modes** → **Remote notifications** sudah dicentang

### 3.3. Verifikasi Info.plist

Pastikan `ios/Runner/Info.plist` sudah memiliki:

```xml
<key>UIBackgroundModes</key>
<array>
    <string>remote-notification</string>
</array>
```

Sudah ada di file saat ini ✅

---

## Langkah 4: Verifikasi AppDelegate.swift

Pastikan `ios/Runner/AppDelegate.swift` sudah dikonfigurasi dengan benar:

```swift
import Flutter
import UIKit
import FirebaseCore
import FirebaseMessaging

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Initialize Firebase
    FirebaseApp.configure()
    
    // Set messaging delegate for handling notifications
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self
      let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
      UNUserNotificationCenter.current().requestAuthorization(
        options: authOptions,
        completionHandler: { _, _ in }
      )
    } else {
      let settings: UIUserNotificationSettings =
        UIUserNotificationSettings(types: [.alert, .badge, .sound], categories: nil)
      application.registerUserNotificationSettings(settings)
    }
    
    application.registerForRemoteNotifications()
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  // Handle APNs token registration
  override func application(_ application: UIApplication,
                            didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
    Messaging.messaging().apnsToken = deviceToken
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }
  
  // Handle APNs token registration failure
  override func application(_ application: UIApplication,
                            didFailToRegisterForRemoteNotificationsWithError error: Error) {
    print("Failed to register for remote notifications: \(error)")
    super.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
  }
}
```

Sudah dikonfigurasi dengan benar ✅

---

## Langkah 5: Install Dependencies

Pastikan semua dependencies sudah terinstall:

```bash
cd D:\Gawean\web\frontend
flutter pub get
cd ios
pod install
cd ..
```

---

## Langkah 6: Testing Push Notifications

### 6.1. Build dan Run di Device Fisik

**PENTING:** Push notifications **TIDAK** bekerja di iOS Simulator. Harus test di device fisik!

1. Connect iPhone/iPad ke Mac/PC
2. Pilih device di Xcode
3. Build dan run:
   ```bash
   flutter run --release
   ```
   atau dari Xcode: **Product** → **Run**

### 6.2. Test dari Firebase Console

1. Buka [Firebase Console](https://console.firebase.google.com/)
2. Pilih project **justusgroup-46e18**
3. Klik **Cloud Messaging** di sidebar kiri
4. Klik **Send test message**
5. Masukkan **FCM registration token**:
   - Token bisa dilihat di log app saat pertama kali dibuka
   - Atau bisa diambil dari backend database (table `member_apps_device_tokens` atau sejenisnya)
6. Masukkan **Notification title** dan **Notification text**
7. Klik **Test**

### 6.3. Test dari Backend API

Jika backend sudah memiliki endpoint untuk send notification, test dari sana.

---

## Troubleshooting

### Error: "No valid 'aps-environment' entitlement found"

**Solusi:**
1. Pastikan **Push Notifications** capability sudah ditambahkan di Xcode
2. Pastikan app di-sign dengan provisioning profile yang support push notifications
3. Rebuild app:
   ```bash
   flutter clean
   flutter pub get
   cd ios && pod install && cd ..
   flutter run
   ```

### Error: "Failed to register for remote notifications"

**Kemungkinan penyebab:**
1. APNs key/certificate belum diupload ke Firebase
2. Bundle ID tidak match antara app dan Firebase
3. Device tidak terhubung ke internet
4. App tidak di-sign dengan provisioning profile yang benar

**Solusi:**
1. Verifikasi APNs key/certificate sudah diupload ke Firebase Console
2. Pastikan Bundle ID di Xcode sama dengan di Firebase
3. Pastikan device terhubung ke internet
4. Pastikan app di-sign dengan provisioning profile yang support push notifications

### Token tidak terdaftar di backend

**Solusi:**
1. Pastikan user sudah login (FCM token hanya terdaftar setelah login)
2. Cek log app untuk melihat apakah ada error saat register token
3. Verifikasi endpoint API `/mobile/member/device-token/register` berfungsi dengan benar

### Notifikasi tidak muncul saat app di foreground

**Ini normal!** Di iOS, notifikasi saat app di foreground ditangani oleh `flutter_local_notifications`. Pastikan:
1. Permission notification sudah diberikan
2. `flutter_local_notifications` sudah dikonfigurasi dengan benar di `fcm_service.dart`

Sudah dikonfigurasi ✅

### Notifikasi tidak muncul saat app di background/terminated

**Solusi:**
1. Pastikan `UIBackgroundModes` dengan `remote-notification` sudah ada di `Info.plist` ✅
2. Pastikan APNs key/certificate sudah diupload ke Firebase
3. Pastikan notification payload memiliki `notification` key (bukan hanya `data`):
   ```json
   {
     "notification": {
       "title": "Test",
       "body": "Test message"
     },
     "data": {
       "type": "test"
     }
   }
   ```

---

## Checklist Setup

- [ ] APNs Authentication Key dibuat di Apple Developer
- [ ] APNs Key diupload ke Firebase Console
- [ ] Bundle ID di Firebase sama dengan di Xcode (`com.ymsoft.member.frontend`)
- [ ] `GoogleService-Info.plist` sudah ada di `ios/Runner/`
- [ ] Push Notifications capability ditambahkan di Xcode
- [ ] Background Modes → Remote notifications dicentang di Xcode
- [ ] App di-sign dengan provisioning profile yang benar
- [ ] App di-test di device fisik (bukan simulator)
- [ ] FCM token berhasil didapat dan terdaftar di backend
- [ ] Test notification berhasil dikirim dan diterima

---

## Referensi

- [Firebase Cloud Messaging for iOS](https://firebase.google.com/docs/cloud-messaging/ios/client)
- [Apple Push Notification Service](https://developer.apple.com/documentation/usernotifications)
- [Flutter Firebase Messaging Plugin](https://pub.dev/packages/firebase_messaging)

---

## Catatan Penting

1. **Push notifications TIDAK bekerja di iOS Simulator** - harus test di device fisik
2. **APNs Authentication Key hanya bisa didownload sekali** - simpan dengan aman!
3. **Provisioning profile harus support push notifications** - pastikan saat membuat di Apple Developer
4. **Background notifications memerlukan `notification` key** di payload, bukan hanya `data`
5. **Permission notification harus diberikan oleh user** - app akan meminta saat pertama kali dibuka

---

**Last Updated:** 2025-01-16

