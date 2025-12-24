# Cara Build Release APK Flutter

## 1. Build APK Release Standar
```bash
flutter build apk --release
```
**Output:** `build/app/outputs/flutter-apk/app-release.apk`
- Ukuran file: ~50-100 MB (tergantung dependencies)
- Mendukung semua arsitektur (arm64-v8a, armeabi-v7a, x86_64)

## 2. Build APK Split per ABI (Recommended - Ukuran Lebih Kecil)
```bash
flutter build apk --release --split-per-abi
```
**Output:** 
- `build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk` (~15-25 MB)
- `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (~15-25 MB)
- `build/app/outputs/flutter-apk/app-x86_64-release.apk` (~15-25 MB)

**Keuntungan:** File lebih kecil, user hanya download sesuai arsitektur device mereka.

## 3. Build APK untuk Arsitektur Tertentu
```bash
# Untuk ARM 64-bit (kebanyakan device modern)
flutter build apk --release --target-platform android-arm64

# Untuk ARM 32-bit (device lama)
flutter build apk --release --target-platform android-arm

# Untuk x86_64 (emulator)
flutter build apk --release --target-platform android-x64
```

## 4. Build dengan Custom Version
```bash
flutter build apk --release --build-name=1.0.0 --build-number=1
```

## 5. Build Android App Bundle (AAB) untuk Google Play Store
```bash
flutter build appbundle --release
```
**Output:** `build/app/outputs/bundle/release/app-release.aab`
- **Wajib digunakan** untuk upload ke Google Play Store
- Google Play akan generate APK otomatis sesuai device user

## 6. Build dengan Obfuscation (Mengamankan Kode)
```bash
flutter build apk --release --obfuscate --split-debug-info=build/app/outputs/symbols
```
**Keuntungan:** Kode lebih aman, sulit di-reverse engineer

## 7. Build dengan Shrinking (Mengurangi Ukuran)
```bash
flutter build apk --release --shrink
```
**Keuntungan:** Menghapus kode yang tidak digunakan, ukuran lebih kecil

## Langkah-langkah Build:

### Sebelum Build:
1. **Pastikan semua dependencies terinstall:**
   ```bash
   flutter pub get
   ```

2. **Pastikan keystore sudah dibuat** (untuk release signing):
   ```bash
   keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

3. **Konfigurasi signing di `android/app/build.gradle`:**
   - Buat file `android/key.properties` dengan isi:
     ```
     storePassword=<password dari keystore>
     keyPassword=<password dari key>
     keyAlias=upload
     storeFile=<path ke keystore>
     ```

### Build APK:
```bash
cd D:\Gawean\YM\web\frontend
flutter clean
flutter pub get
flutter build apk --release --split-per-abi
```

### Lokasi Output:
- **APK:** `build/app/outputs/flutter-apk/`
- **AAB:** `build/app/outputs/bundle/release/`

## Tips:
1. **Gunakan `--split-per-abi`** untuk ukuran file lebih kecil
2. **Gunakan `appbundle`** jika akan upload ke Google Play Store
3. **Test APK** di device fisik sebelum release
4. **Backup keystore** dengan aman (jika hilang, tidak bisa update app di Play Store)

## Troubleshooting:

### Error: "Gradle build failed"
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk --release
```

### Error: "Keystore not found"
- Pastikan file keystore ada dan path di `key.properties` benar
- Atau build tanpa signing dulu untuk testing:
  ```bash
  flutter build apk --release --no-shrink
  ```

### Error: "Out of memory"
- Tambahkan di `android/gradle.properties`:
  ```
  org.gradle.jvmargs=-Xmx4096m -XX:MaxMetaspaceSize=1024m
  ```

