# Cara Build dan Test App di iOS

## 📋 Prerequisites

### 1. Hardware & Software Requirements

- **Mac dengan macOS** (wajib - tidak bisa di Windows/Linux)
- **Xcode** (install dari App Store)
- **CocoaPods** (package manager untuk iOS)
- **Flutter SDK** (sudah terinstall)

### 2. Install Xcode

1. Buka **App Store** di Mac
2. Cari **Xcode**
3. Install (ukuran besar, ~10-15 GB)
4. Setelah install, buka Xcode sekali untuk accept license

### 3. Install CocoaPods

Buka Terminal di Mac dan jalankan:

```bash
sudo gem install cocoapods
```

### 4. Setup iOS Simulator

1. Buka **Xcode**
2. Menu: **Xcode > Settings > Platforms**
3. Download **iOS Simulator** (jika belum ada)
4. Atau bisa install via Xcode: **Window > Devices and Simulators**

## 🔧 Setup Project untuk iOS

### 1. Install Dependencies

```bash
cd D:\Gawean\web\frontend
flutter pub get
```

### 2. Install CocoaPods Dependencies

```bash
cd ios
pod install
cd ..
```

**Catatan:** Jika error, coba:
```bash
cd ios
pod deintegrate
pod install
cd ..
```

### 3. Generate Icon untuk iOS

Edit `pubspec.yaml` dan ubah:

```yaml
flutter_launcher_icons:
  android: true
  ios: true  # Ubah ke true
  image_path: "assets/images/appiconkotak.png"
  adaptive_icon_background: "#000000"
  adaptive_icon_foreground: "assets/images/appiconkotak.png"
  min_sdk_android: 21
  remove_alpha_ios: true
```

Lalu jalankan:

```bash
flutter pub run flutter_launcher_icons
```

## 🧪 Test di iOS Simulator

### 1. List Available Simulators

```bash
flutter devices
```

Atau:

```bash
xcrun simctl list devices
```

### 2. Run di Simulator

**Opsi A: Run dengan Flutter (Recommended)**

```bash
flutter run
```

Flutter akan otomatis pilih simulator yang tersedia.

**Opsi B: Pilih Simulator Manual**

```bash
# List devices
flutter devices

# Run di device tertentu (contoh: iPhone 15 Pro)
flutter run -d "iPhone 15 Pro"
```

**Opsi C: Buka Simulator Manual**

1. Buka **Xcode**
2. Menu: **Xcode > Open Developer Tool > Simulator**
3. Pilih device (contoh: iPhone 15 Pro)
4. Di terminal, jalankan: `flutter run`

### 3. Hot Reload

Saat app running:
- Tekan `r` untuk hot reload
- Tekan `R` untuk hot restart
- Tekan `q` untuk quit

## 📱 Test di Physical Device (iPhone/iPad)

### 1. Setup Apple Developer Account

- **Free Account:** Bisa test di device sendiri (7 hari)
- **Paid Account ($99/tahun):** Full access, bisa publish ke App Store

### 2. Connect iPhone/iPad

1. Connect iPhone ke Mac via USB
2. Trust computer di iPhone
3. Buka **Xcode**
4. Menu: **Window > Devices and Simulators**
5. Pilih iPhone Anda
6. Klik **"Use for Development"**

### 3. Setup Signing

1. Buka project di Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. Pilih **Runner** di sidebar kiri
3. Tab **Signing & Capabilities**
4. Pilih **Team** (Apple ID Anda)
5. Xcode akan otomatis generate provisioning profile

### 4. Run di Device

```bash
flutter devices  # Pastikan iPhone muncul
flutter run -d "iPhone"  # atau nama device Anda
```

## 🏗️ Build untuk iOS

### 1. Build untuk Development

```bash
flutter build ios --debug
```

### 2. Build untuk Release (Production)

```bash
flutter build ios --release
```

**Catatan:** Build release memerlukan:
- Apple Developer Account (paid)
- Signing certificate
- Provisioning profile

### 3. Build IPA (untuk Distribution)

```bash
flutter build ipa
```

Atau via Xcode:
1. Buka: `open ios/Runner.xcworkspace`
2. Menu: **Product > Archive**
3. Setelah selesai, pilih **Distribute App**

## 🔍 Troubleshooting

### Error: "No devices found"

**Solusi:**
```bash
# List devices
flutter devices

# Jika tidak ada, buka Xcode dan install simulator
# Xcode > Settings > Platforms > Download iOS Simulator
```

### Error: "CocoaPods not installed"

**Solusi:**
```bash
sudo gem install cocoapods
cd ios
pod install
cd ..
```

### Error: "Signing for Runner requires a development team"

**Solusi:**
1. Buka: `open ios/Runner.xcworkspace`
2. Pilih **Runner** > **Signing & Capabilities**
3. Pilih **Team** (Apple ID Anda)
4. Atau set **Automatically manage signing**

### Error: "Unable to boot simulator"

**Solusi:**
```bash
# Reset simulator
xcrun simctl shutdown all
xcrun simctl erase all

# Atau restart simulator via Xcode
# Xcode > Window > Devices and Simulators > Right click simulator > Erase All Content and Settings
```

### Error: "Pod install failed"

**Solusi:**
```bash
cd ios
rm -rf Pods
rm Podfile.lock
pod cache clean --all
pod install
cd ..
```

### Error: "Flutter requires a Mac"

**Solusi:**
- iOS development **HARUS** di Mac
- Tidak bisa di Windows/Linux
- Alternatif: Gunakan **MacStadium** atau **MacInCloud** (cloud Mac)
- Atau gunakan **GitHub Actions** dengan Mac runner

## 📝 Checklist untuk Test iOS

- [ ] Mac dengan macOS terinstall
- [ ] Xcode terinstall (dari App Store)
- [ ] CocoaPods terinstall (`sudo gem install cocoapods`)
- [ ] Flutter SDK terinstall
- [ ] iOS Simulator terinstall
- [ ] Dependencies terinstall (`flutter pub get`)
- [ ] CocoaPods dependencies terinstall (`cd ios && pod install`)
- [ ] Icon untuk iOS sudah di-generate (`ios: true` di pubspec.yaml)
- [ ] Run `flutter devices` untuk cek simulator/device
- [ ] Run `flutter run` untuk test

## 🚀 Quick Start Commands

```bash
# 1. Setup
cd D:\Gawean\web\frontend
flutter pub get
cd ios && pod install && cd ..

# 2. Generate icon untuk iOS
# Edit pubspec.yaml: ios: true
flutter pub run flutter_launcher_icons

# 3. List devices
flutter devices

# 4. Run di simulator
flutter run

# 5. Build untuk release
flutter build ios --release
```

## 💡 Tips

1. **Gunakan Simulator untuk Development**
   - Lebih cepat
   - Tidak perlu device fisik
   - Bisa test berbagai ukuran screen

2. **Test di Physical Device untuk Final Testing**
   - Test performance
   - Test push notifications
   - Test camera, GPS, dll

3. **Hot Reload**
   - Gunakan hot reload untuk development cepat
   - Tekan `r` untuk reload
   - Tekan `R` untuk restart

4. **Xcode untuk Advanced Setup**
   - Buka `ios/Runner.xcworkspace` untuk setup signing
   - Buka `ios/Runner.xcodeproj` untuk edit project settings

---

**Catatan Penting:** iOS development **HARUS** di Mac. Tidak bisa di Windows/Linux!

