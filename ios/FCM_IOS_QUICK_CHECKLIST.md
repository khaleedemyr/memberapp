# FCM iOS Setup - Quick Checklist

## ✅ Status Setup Saat Ini

- [x] Firebase Core initialized di `main.dart`
- [x] `GoogleService-Info.plist` ada di `ios/Runner/`
- [x] `AppDelegate.swift` dikonfigurasi untuk Firebase & APNs
- [x] `Info.plist` memiliki `UIBackgroundModes` dengan `remote-notification`
- [x] FCM Service support iOS

## ❌ Yang Perlu Dilakukan

### 1. Apple Developer Portal
- [ ] Buat APNs Authentication Key (`.p8`) atau Certificate (`.p12`)
- [ ] Catat Key ID dan Team ID (jika pakai key)
- [ ] Download file (hanya bisa sekali!)

### 2. Firebase Console
- [ ] Login ke [Firebase Console](https://console.firebase.google.com/)
- [ ] Pilih project: **justusgroup-46e18**
- [ ] Settings → Project settings → Cloud Messaging
- [ ] Upload APNs Key/Certificate
- [ ] Verifikasi Bundle ID: `com.ymsoft.member.frontend`

### 3. Xcode
- [ ] Buka `ios/Runner.xcworkspace` (bukan .xcodeproj!)
- [ ] Runner target → Signing & Capabilities
- [ ] Tambahkan **Push Notifications** capability
- [ ] Pastikan **Background Modes** → **Remote notifications** dicentang
- [ ] Pilih Team untuk signing
- [ ] Verifikasi Bundle ID: `com.ymsoft.member.frontend`

### 4. Testing
- [ ] Build dan run di **device fisik** (bukan simulator!)
- [ ] Cek log untuk FCM token
- [ ] Test kirim notification dari Firebase Console
- [ ] Verifikasi token terdaftar di backend

## ⚠️ Catatan Penting

1. **Push notifications TIDAK bekerja di iOS Simulator**
2. **APNs Key hanya bisa didownload sekali** - simpan dengan aman!
3. **Harus test di device fisik**
4. **Permission notification harus diberikan oleh user**

## 📖 Dokumentasi Lengkap

Lihat `FCM_IOS_SETUP_GUIDE.md` untuk panduan detail.

