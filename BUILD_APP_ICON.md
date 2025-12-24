# Cara Build/Generate App Icon untuk Flutter

## 📋 Prerequisites

Pastikan package `flutter_launcher_icons` sudah terinstall (sudah ada di `pubspec.yaml`).

## 🔧 Cara Build Icon

### 1. Pastikan File Source Icon Ada

File source icon harus ada di:
```
assets/images/appiconkotak.png
```

**Catatan:** Sesuai konfigurasi di `pubspec.yaml`, file yang digunakan adalah `appiconkotak.png`

**Syarat file icon:**
- Format: PNG
- Ukuran minimal: **1024x1024 pixels** (disarankan)
- Background: Transparent (untuk foreground)
- Format: Square (1:1 ratio)

### 2. Jalankan Command Generate Icon

Buka terminal di folder project (`D:\Gawean\web\frontend`) dan jalankan:

```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

Atau bisa juga:

```bash
flutter pub get
dart run flutter_launcher_icons
```

### 3. Hasil Generate

Setelah command selesai, icon akan di-generate ke:

**Android:**
- `android/app/src/main/res/mipmap-*/ic_launcher.png` (berbagai ukuran)
- `android/app/src/main/res/drawable-*/ic_launcher_foreground.png` (foreground)
- `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` (adaptive icon)

**iOS:**
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/` (jika `ios: true`)

## 📝 Konfigurasi di pubspec.yaml

```yaml
flutter_launcher_icons:
  android: true          # Generate untuk Android
  ios: false            # Generate untuk iOS (false = tidak generate)
  image_path: "assets/images/logobulathitam.png"  # File source
  adaptive_icon_background: "#000000"              # Background color (hitam)
  adaptive_icon_foreground: "assets/images/logobulathitam.png"  # Foreground image
  min_sdk_android: 21   # Minimum SDK Android
  remove_alpha_ios: true # Remove alpha channel untuk iOS
```

## 🔄 Jika Ingin Mengubah Icon

### Opsi 1: Ganti File Source

1. Ganti file `assets/images/appiconkotak.png` dengan icon baru
2. Pastikan ukuran minimal 1024x1024 pixels
3. Jalankan: `flutter pub run flutter_launcher_icons`

### Opsi 2: Gunakan File Icon Lain

1. Edit `pubspec.yaml`:
   ```yaml
   flutter_launcher_icons:
     image_path: "assets/images/iconapp.png"  # Ganti ke file lain
     adaptive_icon_foreground: "assets/images/iconapp.png"
   ```

2. Jalankan: `flutter pub run flutter_launcher_icons`

### Opsi 3: Generate untuk iOS Juga

1. Edit `pubspec.yaml`:
   ```yaml
   flutter_launcher_icons:
     android: true
     ios: true  # Ubah ke true
   ```

2. Jalankan: `flutter pub run flutter_launcher_icons`

## 🧪 Test Icon

### Android:
1. Build APK: `flutter build apk`
2. Install di device/emulator
3. Cek icon di launcher

### iOS:
1. Build iOS: `flutter build ios`
2. Install di simulator/device
3. Cek icon di home screen

## ⚠️ Troubleshooting

### Error: "Image path does not exist"
- Pastikan file icon ada di path yang benar
- Cek path di `pubspec.yaml` sesuai dengan lokasi file

### Error: "Image too small"
- Gunakan icon minimal 1024x1024 pixels
- Resize icon jika terlalu kecil

### Icon tidak muncul setelah build
- Clean build: `flutter clean`
- Rebuild: `flutter pub run flutter_launcher_icons`
- Build ulang: `flutter build apk` atau `flutter build ios`

### Adaptive icon tidak muncul (Android)
- Pastikan `min_sdk_android: 21` atau lebih tinggi
- Cek file `ic_launcher.xml` di `mipmap-anydpi-v26/`

## 📋 Checklist

- [ ] File source icon ada di `assets/images/appiconkotak.png`
- [ ] Ukuran icon minimal 1024x1024 pixels
- [ ] Format PNG dengan background transparent
- [ ] Konfigurasi di `pubspec.yaml` sudah benar
- [ ] Jalankan `flutter pub get`
- [ ] Jalankan `flutter pub run flutter_launcher_icons`
- [ ] Icon ter-generate di folder Android/iOS
- [ ] Test dengan build APK/IPA

---

**Command lengkap untuk build icon:**

```bash
cd D:\Gawean\web\frontend
flutter pub get
flutter pub run flutter_launcher_icons
```

