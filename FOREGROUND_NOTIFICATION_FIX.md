# Fix: Notifikasi Kadang Masuk Kadang Tidak (Foreground)

## 🔴 Masalah

Notifikasi kadang masuk kadang tidak, terutama saat app di **foreground** (app terbuka).

**Log menunjukkan:**
```
Received foreground message: 0:1764763275372183%fda72543fda72543
Message data: {type: test, ...}
Message notification: Test Notification
```

Tapi notifikasi **tidak muncul secara visual**.

## 🔍 Penyebab

Di Flutter, ketika app di **foreground**, FCM tidak otomatis menampilkan notifikasi secara visual. Notifikasi hanya diterima di log, tapi tidak muncul di notification tray.

**Solusi:** Gunakan **Local Notifications** untuk menampilkan notifikasi saat app di foreground.

## ✅ Solusi yang Sudah Diimplementasikan

### 1. Tambah Package `flutter_local_notifications`

Sudah ditambahkan di `pubspec.yaml`:
```yaml
flutter_local_notifications: ^18.0.1
```

### 2. Initialize Local Notifications

Di `FCMService.initialize()`, sudah ditambahkan:
- Initialize `FlutterLocalNotificationsPlugin`
- Setup Android & iOS notification channels
- Handle notification tap

### 3. Show Local Notification untuk Foreground Messages

Saat menerima foreground message, sekarang akan:
- Menampilkan local notification secara visual
- Dengan sound, vibration, dan badge
- Bisa di-tap untuk handle action

## 📋 Langkah Setup

### 1. Install Dependencies

```bash
cd frontend
flutter pub get
```

### 2. Rebuild App

```bash
flutter clean
flutter run
```

### 3. Test Notifikasi

Setelah rebuild, test dengan:
```bash
php artisan fcm:test --member_id=1
```

**Sekarang notifikasi akan muncul:**
- ✅ Saat app di **foreground** (app terbuka)
- ✅ Saat app di **background** (app di background)
- ✅ Saat app **terminated** (app ditutup)

## 🎯 Cara Kerja

### Sebelum Fix:
1. **Foreground:** Notifikasi diterima tapi tidak muncul visual ❌
2. **Background:** Notifikasi muncul ✅
3. **Terminated:** Notifikasi muncul ✅

### Setelah Fix:
1. **Foreground:** Local notification muncul ✅
2. **Background:** Notifikasi muncul ✅
3. **Terminated:** Notifikasi muncul ✅

## 🔧 Konfigurasi Notification Channel (Android)

Notification channel sudah dikonfigurasi dengan:
- **Channel ID:** `fcm_channel`
- **Channel Name:** `FCM Notifications`
- **Importance:** High
- **Priority:** High
- **Sound:** Enabled
- **Vibration:** Enabled

## 📱 Test Scenarios

### Test 1: App di Foreground
1. Buka app (pastikan app terbuka)
2. Kirim notifikasi: `php artisan fcm:test --member_id=1`
3. **Hasil:** Notifikasi harus muncul di notification tray ✅

### Test 2: App di Background
1. Minimize app (app di background)
2. Kirim notifikasi: `php artisan fcm:test --member_id=1`
3. **Hasil:** Notifikasi harus muncul di notification tray ✅

### Test 3: App Terminated
1. Tutup app sepenuhnya
2. Kirim notifikasi: `php artisan fcm:test --member_id=1`
3. **Hasil:** Notifikasi harus muncul di notification tray ✅

## 🐛 Troubleshooting

### Notifikasi Masih Tidak Muncul di Foreground

1. **Check permission:**
   - Android: Settings → Apps → Your App → Notifications → Enable
   - iOS: Settings → Notifications → Your App → Enable

2. **Check log:**
   ```
   Local notifications initialized successfully
   Received foreground message: ...
   ```

3. **Check notification channel:**
   - Android: Settings → Apps → Your App → Notifications → Check channel "FCM Notifications"

### Notifikasi Muncul Tapi Tidak Ada Sound

1. **Check device volume**
2. **Check notification channel settings:**
   - Channel harus enable sound
   - Device tidak dalam silent mode

### Notifikasi Muncul Tapi Tidak Bisa Di-Tap

1. **Check `onDidReceiveNotificationResponse`:**
   - Handler sudah di-setup di `FCMService.initialize()`
   - Bisa ditambahkan logic untuk handle tap

## ✅ Checklist

- [ ] `flutter_local_notifications` sudah di-install (`flutter pub get`)
- [ ] App sudah di-rebuild setelah update
- [ ] Permission notification sudah di-enable
- [ ] Test notifikasi di foreground - harus muncul ✅
- [ ] Test notifikasi di background - harus muncul ✅
- [ ] Test notifikasi saat terminated - harus muncul ✅

## 📝 Catatan Penting

1. **Local Notifications hanya untuk Foreground:**
   - Background & Terminated: FCM otomatis handle
   - Foreground: Perlu local notification

2. **Notification Channel (Android):**
   - Channel dibuat otomatis saat pertama kali initialize
   - User bisa disable channel di Settings
   - Pastikan channel tidak di-disable

3. **Permission:**
   - Android: Permission otomatis granted
   - iOS: Perlu request permission (sudah di-handle)

## 🔗 File yang Terlibat

- `lib/services/fcm_service.dart` - FCM Service dengan local notifications
- `pubspec.yaml` - Dependencies
- `lib/main.dart` - Initialize FCM Service

## 🎉 Hasil

Setelah fix ini, notifikasi akan **selalu muncul** baik app di foreground, background, atau terminated!

