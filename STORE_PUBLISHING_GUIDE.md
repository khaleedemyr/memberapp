# Panduan Update/Publish Aplikasi ke Play Store & App Store

Panduan lengkap untuk mengupdate atau mempublish aplikasi Flutter ke Google Play Store dan Apple App Store.

## 📋 Informasi Aplikasi Saat Ini

- **Package Name (Android):** `com.ymsoft.member.frontend`
- **Bundle ID (iOS):** `com.ymsoft.member.frontend`
- **Current Version:** `1.0.0+1`
- **App Name:** Justus Group Member App
- **Framework:** Flutter (sebelumnya React Native)

---

## 🔍 Skenario: Update vs Publish Baru

### Skenario 1: Update App yang Sudah Ada (Recommended)

**Jika app React Native yang lama menggunakan package name/bundle ID yang SAMA:**
- ✅ User akan mendapat update otomatis
- ✅ Data user tetap tersimpan (jika menggunakan shared storage)
- ✅ Rating dan review tetap ada
- ✅ Download count tetap berlanjut

**Cara cek package name app lama:**
- **Android:** Cek di Google Play Console → App → Setup → App details
- **iOS:** Cek di App Store Connect → App Information → Bundle ID

### Skenario 2: Publish App Baru

**Jika app React Native yang lama menggunakan package name/bundle ID yang BERBEDA:**
- ⚠️ Ini akan menjadi app baru di store
- ⚠️ User harus install ulang (tidak otomatis update)
- ⚠️ Rating dan review mulai dari 0
- ⚠️ Download count mulai dari 0

**Kapan harus publish app baru:**
- Package name/bundle ID berbeda
- Ingin membuat app terpisah (misal: versi baru dengan nama berbeda)
- App lama akan dihapus dari store

---

## 🤖 Google Play Store (Android)

### Persiapan Sebelum Upload

#### 1. Buat/Update Keystore untuk Signing

**PENTING:** Setiap app di Play Store HARUS di-sign dengan keystore yang sama untuk setiap update!

**Jika sudah punya keystore dari app React Native:**
- Gunakan keystore yang sama
- Simpan file `.jks` atau `.keystore` dengan aman
- Catat password dan alias

**Jika belum punya keystore atau mau buat baru:**

```bash
cd D:\Gawean\web\frontend\android
keytool -genkey -v -keystore justus-member-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias justus-member-key
```

Isi informasi yang diminta:
- Password keystore (simpan dengan aman!)
- Password alias (bisa sama dengan keystore)
- Nama, organisasi, dll

**Simpan keystore di lokasi aman:**
- Copy ke `android/app/justus-member-release-key.jks`
- **JANGAN commit keystore ke Git!**
- Backup keystore di tempat aman (cloud storage, USB drive, dll)

#### 2. Konfigurasi Signing di build.gradle.kts

Edit `android/app/build.gradle.kts`:

```kotlin
android {
    // ... existing code ...

    signingConfigs {
        create("release") {
            storeFile = file("../justus-member-release-key.jks")
            storePassword = System.getenv("KEYSTORE_PASSWORD") ?: "your-keystore-password"
            keyAlias = "justus-member-key"
            keyPassword = System.getenv("KEY_PASSWORD") ?: "your-key-password"
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            // Optional: Enable ProGuard/R8 for code obfuscation
            isMinifyEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}
```

**Untuk keamanan lebih baik, gunakan environment variables:**

Buat file `android/key.properties` (JANGAN commit ke Git!):

```properties
storePassword=your-keystore-password
keyPassword=your-key-password
keyAlias=justus-member-key
storeFile=justus-member-release-key.jks
```

Lalu update `build.gradle.kts`:

```kotlin
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    // ... existing code ...

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}
```

#### 3. Update Version

Edit `pubspec.yaml`:

```yaml
version: 1.0.1+2  # Format: versionName+versionCode
```

- **versionName** (1.0.1): Versi yang terlihat user
- **versionCode** (+2): Harus lebih besar dari versi sebelumnya di Play Store

**Cara cek versionCode terakhir:**
- Google Play Console → Release → Production/Testing → Lihat version code terakhir

#### 4. Build App Bundle (AAB)

```bash
cd D:\Gawean\web\frontend
flutter build appbundle --release
```

File output: `build/app/outputs/bundle/release/app-release.aab`

**PENTING:** Play Store sekarang **HANYA menerima AAB**, bukan APK!

### Upload ke Play Store

#### 1. Login ke Google Play Console

1. Buka [Google Play Console](https://play.google.com/console/)
2. Pilih app yang sesuai (atau buat app baru jika berbeda package name)

#### 2. Upload AAB

1. Di sidebar, pilih **Production** (atau **Testing** untuk testing dulu)
2. Klik **Create new release**
3. Upload file `app-release.aab`
4. Isi **Release name** (contoh: "1.0.1 - Flutter Migration")
5. Isi **Release notes**:
   ```
   - Migrated to Flutter framework
   - Improved performance and stability
   - Bug fixes and improvements
   ```
6. Klik **Save** → **Review release** → **Start rollout to Production**

#### 3. Checklist Sebelum Rollout

- [ ] App sudah di-test di berbagai device
- [ ] Version code lebih besar dari versi sebelumnya
- [ ] Release notes sudah diisi
- [ ] Content rating sudah diupdate (jika perlu)
- [ ] Privacy policy URL sudah valid (jika diperlukan)
- [ ] Screenshots dan assets sudah diupdate (jika perlu)

#### 4. Review Process

- Google akan review app (biasanya 1-7 hari)
- Setelah approved, app akan otomatis tersedia di Play Store
- User yang sudah install app lama akan mendapat update notification

---

## 🍎 Apple App Store (iOS)

### Persiapan Sebelum Upload

#### 1. Apple Developer Account

- Pastikan punya **Apple Developer Program** membership ($99/tahun)
- Login ke [Apple Developer Portal](https://developer.apple.com/account/)

#### 2. Setup App di App Store Connect

1. Buka [App Store Connect](https://appstoreconnect.apple.com/)
2. Pilih **My Apps**
3. **Jika update app yang sudah ada:**
   - Pilih app yang sesuai dengan Bundle ID `com.ymsoft.member.frontend`
4. **Jika publish app baru:**
   - Klik **+** → **New App**
   - Isi informasi:
     - **Platform:** iOS
     - **Name:** Justus Group Member App
     - **Primary Language:** English (atau sesuai)
     - **Bundle ID:** `com.ymsoft.member.frontend`
     - **SKU:** `justus-member-ios` (unique identifier)

#### 3. Setup Certificates & Provisioning Profiles

**3.1. Buat App ID (jika belum ada)**

1. [Apple Developer Portal](https://developer.apple.com/account/) → **Certificates, Identifiers & Profiles**
2. Pilih **Identifiers** → **+**
3. Pilih **App IDs** → **Continue**
4. Pilih **App**
5. Isi **Description:** Justus Group Member App
6. Isi **Bundle ID:** `com.ymsoft.member.frontend` (Exact)
7. Centang **Push Notifications** (penting untuk FCM!)
8. Centang capabilities lain yang diperlukan
9. **Register**

**3.2. Buat Distribution Certificate**

1. **Certificates** → **+**
2. Pilih **Apple Distribution** (untuk App Store)
3. Ikuti instruksi untuk membuat CSR (Certificate Signing Request):
   - Buka **Keychain Access** di Mac
   - **Keychain Access** → **Certificate Assistant** → **Request a Certificate From a Certificate Authority**
   - Isi email dan nama, pilih **Save to disk**
4. Upload CSR ke Apple Developer Portal
5. Download certificate (`.cer`)
6. Double-click untuk install ke Keychain

**3.3. Buat Provisioning Profile**

1. **Profiles** → **+**
2. Pilih **App Store** (untuk distribution)
3. Pilih **App ID:** `com.ymsoft.member.frontend`
4. Pilih **Certificate:** Distribution certificate yang baru dibuat
5. Isi **Profile Name:** `Justus Member App Store`
6. **Generate** → **Download**
7. Double-click untuk install ke Xcode

#### 4. Konfigurasi di Xcode

1. Buka project:
   ```bash
   cd D:\Gawean\web\frontend
   open ios/Runner.xcworkspace
   ```

2. Pilih **Runner** target → **Signing & Capabilities**

3. **Automatic signing:**
   - Centang **Automatically manage signing**
   - Pilih **Team** (Apple Developer Team)
   - Xcode akan otomatis menggunakan provisioning profile yang sesuai

4. **Manual signing (jika perlu):**
   - Uncheck **Automatically manage signing**
   - Pilih **Provisioning Profile:** Profile yang sudah dibuat
   - Pilih **Signing Certificate:** Distribution certificate

5. Verifikasi:
   - **Bundle Identifier:** `com.ymsoft.member.frontend`
   - **Version:** `1.0.1` (dari `pubspec.yaml`)
   - **Build:** `2` (dari `pubspec.yaml`)

#### 5. Update Version

Edit `pubspec.yaml`:

```yaml
version: 1.0.1+2  # Format: versionName+buildNumber
```

- **versionName** (1.0.1): Versi yang terlihat user
- **buildNumber** (+2): Harus lebih besar dari build sebelumnya di App Store

**Cara cek build number terakhir:**
- App Store Connect → App → App Store → Versions → Lihat build number terakhir

#### 6. Build IPA untuk App Store

**Opsi A: Build dari Xcode (Recommended)**

1. Di Xcode, pilih **Any iOS Device** atau device fisik (bukan simulator)
2. **Product** → **Archive**
3. Tunggu sampai archive selesai
4. Window **Organizer** akan terbuka
5. Pilih archive yang baru dibuat
6. Klik **Distribute App**
7. Pilih **App Store Connect**
8. Pilih **Upload**
9. Pilih **Automatically manage signing** (atau pilih provisioning profile manual)
10. Klik **Upload**
11. Tunggu sampai upload selesai

**Opsi B: Build dari Command Line**

```bash
cd D:\Gawean\web\frontend
flutter build ipa --release
```

File output: `build/ios/ipa/*.ipa`

Lalu upload ke App Store Connect menggunakan **Transporter** app atau **Xcode Organizer**.

### Upload ke App Store Connect

#### 1. Upload Build

**Menggunakan Xcode (Recommended):**
- Sudah dijelaskan di langkah 6 di atas

**Menggunakan Transporter:**
1. Download [Transporter](https://apps.apple.com/app/transporter/id1450874784) dari Mac App Store
2. Buka Transporter
3. Drag & drop file `.ipa`
4. Klik **Deliver**
5. Tunggu sampai upload selesai

#### 2. Setup App Information di App Store Connect

1. Buka [App Store Connect](https://appstoreconnect.apple.com/)
2. Pilih app
3. Pilih **App Store** tab
4. **Jika update app yang sudah ada:**
   - Klik **+ Version** atau edit versi yang sudah ada
   - Pilih build yang baru diupload
5. **Jika publish app baru:**
   - Isi semua informasi yang diperlukan:
     - **Screenshots** (wajib untuk berbagai ukuran device)
     - **App Description**
     - **Keywords**
     - **Support URL**
     - **Marketing URL** (opsional)
     - **Privacy Policy URL** (wajib untuk beberapa kategori)
     - **Category**
     - **Content Rights**
     - **Age Rating**
     - **App Review Information**
     - **Version Information**

#### 3. Submit for Review

1. Setelah semua informasi lengkap, klik **Submit for Review**
2. Isi **Export Compliance** (jika diperlukan)
3. Isi **Advertising Identifier** (jika app menggunakan advertising)
4. Klik **Submit**

#### 4. Review Process

- Apple akan review app (biasanya 1-3 hari, bisa lebih lama)
- Status bisa dicek di App Store Connect → **App Review**
- Jika ada masalah, Apple akan mengirim email dengan detail
- Setelah approved, app akan otomatis tersedia di App Store (atau sesuai jadwal yang ditentukan)

---

## 📝 Checklist Sebelum Publish

### Umum
- [ ] App sudah di-test di berbagai device (Android & iOS)
- [ ] Tidak ada crash atau bug critical
- [ ] Version number sudah diupdate
- [ ] Release notes sudah disiapkan
- [ ] Screenshots sudah disiapkan (untuk App Store)
- [ ] Privacy policy URL sudah valid (jika diperlukan)
- [ ] App icon sudah sesuai dengan guidelines

### Android (Play Store)
- [ ] Keystore sudah dibuat/disiapkan
- [ ] Signing sudah dikonfigurasi di `build.gradle.kts`
- [ ] AAB sudah di-build dengan benar
- [ ] Version code lebih besar dari versi sebelumnya
- [ ] Content rating sudah diupdate
- [ ] Target audience sudah sesuai

### iOS (App Store)
- [ ] Apple Developer Account aktif
- [ ] App ID sudah dibuat
- [ ] Distribution certificate sudah dibuat
- [ ] Provisioning profile sudah dibuat dan diinstall
- [ ] Signing sudah dikonfigurasi di Xcode
- [ ] IPA sudah di-build dengan benar
- [ ] Build number lebih besar dari build sebelumnya
- [ ] Semua informasi app sudah diisi di App Store Connect
- [ ] Screenshots untuk berbagai ukuran device sudah disiapkan

---

## 🔄 Update App yang Sudah Ada

### Jika Package Name/Bundle ID SAMA

**Android:**
1. Pastikan menggunakan keystore yang SAMA dengan app sebelumnya
2. Build AAB dengan version code lebih besar
3. Upload ke Play Store → Production
4. User akan mendapat update otomatis

**iOS:**
1. Pastikan menggunakan Bundle ID yang SAMA
2. Build IPA dengan build number lebih besar
3. Upload ke App Store Connect
4. Update app information di App Store Connect
5. Submit for review
6. User akan mendapat update otomatis setelah approved

### Jika Package Name/Bundle ID BERBEDA

Ini akan menjadi app baru:
- User harus install ulang
- Rating dan review mulai dari 0
- Download count mulai dari 0

**Rekomendasi:**
- Jika memungkinkan, gunakan package name/bundle ID yang sama dengan app lama
- Atau, buat migration guide untuk user (dalam app atau website)

---

## 🚨 Troubleshooting

### Android: "Upload failed: You need to use a different version code"

**Solusi:**
- Version code harus lebih besar dari versi sebelumnya
- Cek version code terakhir di Play Console
- Update `pubspec.yaml`: `version: 1.0.1+3` (angka setelah + harus lebih besar)

### Android: "App not signed with the correct certificate"

**Solusi:**
- Pastikan menggunakan keystore yang SAMA dengan app sebelumnya
- Jika keystore hilang, tidak bisa update app yang sudah ada (harus publish app baru)

### iOS: "No valid provisioning profile found"

**Solusi:**
1. Pastikan provisioning profile sudah dibuat dan diinstall
2. Di Xcode, pilih **Runner** → **Signing & Capabilities**
3. Pilih **Team** yang benar
4. Pastikan **Bundle Identifier** sama dengan App ID

### iOS: "Invalid Bundle"

**Solusi:**
- Pastikan build untuk **Any iOS Device** atau device fisik (bukan simulator)
- Pastikan menggunakan **Release** configuration
- Pastikan semua dependencies sudah terinstall: `cd ios && pod install`

---

## 📚 Referensi

- [Flutter: Build and release an Android app](https://docs.flutter.dev/deployment/android)
- [Flutter: Build and release an iOS app](https://docs.flutter.dev/deployment/ios)
- [Google Play Console Help](https://support.google.com/googleplay/android-developer)
- [App Store Connect Help](https://help.apple.com/app-store-connect/)

---

## 💡 Tips

1. **Selalu test di device fisik** sebelum publish
2. **Gunakan staging/testing track** dulu sebelum production
3. **Simpan keystore dengan aman** - jika hilang, tidak bisa update app Android
4. **Backup semua certificates dan provisioning profiles**
5. **Update version number secara konsisten** (semantic versioning: MAJOR.MINOR.PATCH)
6. **Siapkan release notes yang informatif** untuk user
7. **Monitor crash reports** setelah publish (Firebase Crashlytics, Sentry, dll)

---

**Last Updated:** 2025-01-16

