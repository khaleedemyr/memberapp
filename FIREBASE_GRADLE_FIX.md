# Fix: Firebase Gradle Configuration Error

## 🔴 Error yang Muncul

```
Failed to load FirebaseOptions from resource. Check that you have defined values.xml correctly.
```

## 🔍 Penyebab

Firebase tidak bisa load konfigurasi karena:
1. **`google-services.json` tidak ter-process oleh Gradle**
2. **Plugin `com.google.gms.google-services` belum di-apply**
3. **Dependency `com.google.gms:google-services` belum ditambahkan**

## ✅ Solusi

### 1. Check File `android/build.gradle` (Project Level)

File: `android/build.gradle`

Pastikan ada:
```gradle
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath 'com.android.tools.build:gradle:8.1.0'  // atau versi terbaru
        classpath 'com.google.gms:google-services:4.4.0'  // ← HARUS ADA!
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}
```

### 2. Check File `android/app/build.gradle` (App Level)

File: `android/app/build.gradle`

Pastikan di **BAGIAN BAWAH** file ada:
```gradle
apply plugin: 'com.android.application'
apply plugin: 'com.google.gms.google-services'  // ← HARUS ADA di bagian bawah!
```

**PENTING:** Plugin `com.google.gms.google-services` harus di-apply **SETELAH** plugin `com.android.application`.

### 3. Verifikasi `google-services.json`

Pastikan file ada di:
```
android/app/google-services.json
```

### 4. Clean dan Rebuild

```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

## 📝 Contoh File Lengkap

### `android/build.gradle`:
```gradle
buildscript {
    ext.kotlin_version = '1.9.0'
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath 'com.android.tools.build:gradle:8.1.0'
        classpath "org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlin_version"
        classpath 'com.google.gms:google-services:4.4.0'  // ← HARUS ADA!
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.buildDir = '../build'
subprojects {
    project.buildDir = "${rootProject.buildDir}/${project.name}"
}
subprojects {
    project.evaluationDependsOn(':app')
}

tasks.register("clean", Delete) {
    delete rootProject.buildDir
}
```

### `android/app/build.gradle` (bagian bawah):
```gradle
// ... kode lainnya ...

dependencies {
    // ... dependencies lainnya ...
}

// HARUS di bagian paling bawah!
apply plugin: 'com.google.gms.google-services'
```

## 🐛 Troubleshooting

### Masih error setelah update build.gradle?

1. **Check apakah plugin sudah di-apply:**
   ```bash
   # Cari di android/app/build.gradle
   grep -n "google-services" android/app/build.gradle
   
   # Harus muncul: apply plugin: 'com.google.gms.google-services'
   ```

2. **Check apakah classpath sudah ada:**
   ```bash
   # Cari di android/build.gradle
   grep -n "google-services" android/build.gradle
   
   # Harus muncul: classpath 'com.google.gms:google-services:4.4.0'
   ```

3. **Sync Gradle:**
   - Buka Android Studio
   - File → Sync Project with Gradle Files
   - Atau: `./gradlew --refresh-dependencies`

### Error "Plugin with id 'com.google.gms.google-services' not found"?

- ✅ Pastikan `classpath 'com.google.gms:google-services:4.4.0'` ada di `android/build.gradle`
- ✅ Pastikan `repositories { google() }` ada di `buildscript` dan `allprojects`

### File google-services.json tidak ter-process?

- ✅ Pastikan file ada di `android/app/google-services.json`
- ✅ Pastikan `apply plugin: 'com.google.gms.google-services'` ada di `android/app/build.gradle`
- ✅ Pastikan plugin di-apply **SETELAH** `apply plugin: 'com.android.application'`

## ✅ Checklist

- [ ] `android/build.gradle` sudah include `classpath 'com.google.gms:google-services:4.4.0'`
- [ ] `android/app/build.gradle` sudah include `apply plugin: 'com.google.gms.google-services'`
- [ ] Plugin di-apply **SETELAH** `apply plugin: 'com.android.application'`
- [ ] `google-services.json` ada di `android/app/google-services.json`
- [ ] Sudah run `flutter clean` dan `./gradlew clean`
- [ ] Sudah rebuild app
- [ ] Log menunjukkan "Firebase initialized successfully" (bukan error)

## 🔗 File yang Perlu Di-Check

1. `android/build.gradle` - Project level
2. `android/app/build.gradle` - App level
3. `android/app/google-services.json` - Firebase config

## ⚠️ Catatan Penting

1. **Urutan plugin penting:**
   ```gradle
   apply plugin: 'com.android.application'  // ← DULU
   // ... kode lainnya ...
   apply plugin: 'com.google.gms.google-services'  // ← SETELAH
   ```

2. **Classpath harus di buildscript:**
   ```gradle
   buildscript {
       dependencies {
           classpath 'com.google.gms:google-services:4.4.0'  // ← Di sini!
       }
   }
   ```

3. **Clean build wajib setelah update:**
   - Setelah update `build.gradle`, selalu clean build
   - `flutter clean` + `./gradlew clean` + rebuild

