# Store Publishing - Quick Checklist

## 🔍 Tentukan Skenario

**Cek package name/bundle ID app React Native yang lama:**
- [ ] Android: Cek di Google Play Console
- [ ] iOS: Cek di App Store Connect

**Jika SAMA dengan app Flutter saat ini (`com.ymsoft.member.frontend`):**
- ✅ **UPDATE** app yang sudah ada (user dapat update otomatis)

**Jika BERBEDA:**
- ⚠️ **PUBLISH BARU** (user harus install ulang)

---

## 🤖 Android (Play Store)

### Persiapan
- [ ] Keystore sudah dibuat/disiapkan (atau gunakan yang lama jika update)
- [ ] Konfigurasi signing di `android/app/build.gradle.kts`
- [ ] Update version di `pubspec.yaml` (version code harus lebih besar)
- [ ] Test app di device fisik

### Build & Upload
- [ ] Build AAB: `flutter build appbundle --release`
- [ ] Login ke [Google Play Console](https://play.google.com/console/)
- [ ] Upload AAB ke Production (atau Testing dulu)
- [ ] Isi release notes
- [ ] Submit untuk review

### Checklist Sebelum Submit
- [ ] Version code lebih besar dari versi sebelumnya
- [ ] Release notes sudah diisi
- [ ] Content rating sudah sesuai
- [ ] Privacy policy URL valid (jika diperlukan)

---

## 🍎 iOS (App Store)

### Persiapan
- [ ] Apple Developer Account aktif ($99/tahun)
- [ ] App ID sudah dibuat di Apple Developer Portal
- [ ] Distribution certificate sudah dibuat
- [ ] Provisioning profile sudah dibuat dan diinstall
- [ ] Update version di `pubspec.yaml` (build number harus lebih besar)
- [ ] Test app di device fisik (bukan simulator!)

### Setup di Xcode
- [ ] Buka `ios/Runner.xcworkspace`
- [ ] Runner target → Signing & Capabilities
- [ ] Pilih Team (Apple Developer Team)
- [ ] Verifikasi Bundle ID: `com.ymsoft.member.frontend`
- [ ] Enable Push Notifications (jika belum)
- [ ] Enable Background Modes → Remote notifications

### Build & Upload
- [ ] Build IPA: `flutter build ipa --release` (atau Archive dari Xcode)
- [ ] Upload ke App Store Connect (via Xcode Organizer atau Transporter)
- [ ] Login ke [App Store Connect](https://appstoreconnect.apple.com/)
- [ ] Pilih app → App Store tab
- [ ] Pilih build yang baru diupload
- [ ] Isi semua informasi app (screenshots, description, dll)
- [ ] Submit for Review

### Checklist Sebelum Submit
- [ ] Build number lebih besar dari build sebelumnya
- [ ] Screenshots untuk berbagai ukuran device sudah ada
- [ ] App description sudah diisi
- [ ] Privacy policy URL valid (jika diperlukan)
- [ ] App review information sudah diisi
- [ ] Age rating sudah sesuai

---

## ⚠️ Catatan Penting

### Android
1. **Keystore HARUS sama** dengan app sebelumnya (jika update)
2. **Jika keystore hilang**, tidak bisa update app yang sudah ada
3. **Play Store hanya menerima AAB**, bukan APK
4. **Version code harus lebih besar** dari versi sebelumnya

### iOS
1. **Build HARUS di device fisik**, tidak bisa di simulator
2. **Provisioning profile harus sesuai** dengan Bundle ID
3. **Build number harus lebih besar** dari build sebelumnya
4. **Review process bisa 1-3 hari** (atau lebih lama)

---

## 📋 Informasi App Saat Ini

- **Package Name (Android):** `com.ymsoft.member.frontend`
- **Bundle ID (iOS):** `com.ymsoft.member.frontend`
- **Current Version:** `1.0.0+1`

---

## 📖 Dokumentasi Lengkap

Lihat `STORE_PUBLISHING_GUIDE.md` untuk panduan detail dengan langkah-langkah lengkap.

