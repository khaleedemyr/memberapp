# 🔗 Flutter API Connection Guide

## ✅ **Status: UPDATED & READY**

API Service sudah di-update untuk terhubung dengan Laravel controller yang baru!

---

## 📋 **Endpoint yang Tersedia**

### **Public Endpoints (Tidak Perlu Auth)**

1. **GET Brands**
   - Endpoint: `/api/mobile/member/brands`
   - Method: `ApiService.getBrands()`

2. **GET Rewards**
   - Endpoint: `/api/mobile/member/rewards`
   - Method: `ApiService.getRewards()`

3. **GET Banners**
   - Endpoint: `/api/mobile/member/banners`
   - Method: `ApiService.getBanners()`

### **Protected Endpoints (Perlu Auth Token)**

4. **POST Register Device Token**
   - Endpoint: `/api/mobile/member/device-token/register`
   - Method: `ApiService.registerDeviceToken()`

5. **POST Unregister Device Token**
   - Endpoint: `/api/mobile/member/device-token/unregister`
   - Method: `ApiService.unregisterDeviceToken()`

6. **GET Device Tokens**
   - Endpoint: `/api/mobile/member/device-token`
   - Method: `ApiService.getDeviceTokens()`

---

## 🚀 **Cara Menggunakan**

### **1. Get Brands (Public)**

```dart
import 'package:justus_group/services/api_service.dart';
import 'package:justus_group/models/brand.dart';

// Di dalam widget atau function
try {
  final brandsData = await ApiService.getBrands();
  final brands = brandsData.map((json) => Brand.fromJson(json)).toList();
  
  // Gunakan brands
  print('Total brands: ${brands.length}');
  for (var brand in brands) {
    print('Brand: ${brand.name}');
  }
} catch (e) {
  print('Error: $e');
}
```

### **2. Get Rewards (Public)**

```dart
import 'package:justus_group/services/api_service.dart';
import 'package:justus_group/models/reward.dart';

try {
  final rewardsData = await ApiService.getRewards();
  final rewards = rewardsData.map((json) => Reward.fromJson(json)).toList();
  
  // Gunakan rewards
  print('Total rewards: ${rewards.length}');
  for (var reward in rewards) {
    print('Reward: ${reward.itemName} - ${reward.pointsDisplay}');
  }
} catch (e) {
  print('Error: $e');
}
```

### **3. Get Banners (Public)**

```dart
import 'package:justus_group/services/api_service.dart';
import 'package:justus_group/models/banner.dart';

try {
  final bannersData = await ApiService.getBanners();
  final banners = bannersData.map((json) => Banner.fromJson(json)).toList();
  
  // Gunakan banners
  print('Total banners: ${banners.length}');
  for (var banner in banners) {
    print('Banner: ${banner.title}');
  }
} catch (e) {
  print('Error: $e');
}
```

### **4. Register Device Token (Protected)**

```dart
import 'package:justus_group/services/api_service.dart';
import 'package:justus_group/services/auth_service.dart';
import 'dart:io';

// Setelah user login, register device token
Future<void> registerDeviceToken() async {
  try {
    // Get auth token dari AuthService
    final authToken = await AuthService.getUserToken();
    
    if (authToken == null) {
      print('User not logged in');
      return;
    }
    
    // Get FCM token (contoh, sesuaikan dengan implementasi FCM Anda)
    String? fcmToken = 'your_fcm_token_here';
    
    if (fcmToken == null) {
      print('FCM token not available');
      return;
    }
    
    // Register device token
    final result = await ApiService.registerDeviceToken(
      deviceToken: fcmToken,
      deviceType: Platform.isAndroid ? 'android' : 'ios',
      deviceId: 'unique_device_id', // Optional
      appVersion: '1.0.0', // Optional
      authToken: authToken,
    );
    
    if (result['success'] == true) {
      print('Device token registered successfully');
    } else {
      print('Failed to register device token');
    }
  } catch (e) {
    print('Error registering device token: $e');
  }
}
```

### **5. Unregister Device Token (Protected)**

```dart
import 'package:justus_group/services/api_service.dart';
import 'package:justus_group/services/auth_service.dart';

// Saat user logout, unregister device token
Future<void> unregisterDeviceToken() async {
  try {
    final authToken = await AuthService.getUserToken();
    
    if (authToken == null) {
      return;
    }
    
    // Get FCM token yang tersimpan
    String? fcmToken = 'your_fcm_token_here';
    
    if (fcmToken == null) {
      return;
    }
    
    // Unregister device token
    final result = await ApiService.unregisterDeviceToken(
      deviceToken: fcmToken,
      authToken: authToken,
    );
    
    if (result['success'] == true) {
      print('Device token unregistered successfully');
    }
  } catch (e) {
    print('Error unregistering device token: $e');
  }
}
```

### **6. Get Device Tokens (Protected)**

```dart
import 'package:justus_group/services/api_service.dart';
import 'package:justus_group/services/auth_service.dart';

Future<void> getMyDeviceTokens() async {
  try {
    final authToken = await AuthService.getUserToken();
    
    if (authToken == null) {
      print('User not logged in');
      return;
    }
    
    final tokens = await ApiService.getDeviceTokens(
      authToken: authToken,
    );
    
    print('Total active device tokens: ${tokens.length}');
    for (var token in tokens) {
      print('Device: ${token['device_type']} - ${token['device_token']}');
    }
  } catch (e) {
    print('Error: $e');
  }
}
```

---

## 🔧 **Base URL Configuration**

Base URL sudah dikonfigurasi otomatis berdasarkan platform:

```dart
// Di api_service.dart
static String get baseUrl {
  if (kIsWeb) {
    return 'http://localhost:8000/api';
  } else if (Platform.isAndroid) {
    // Android Emulator: 10.0.2.2
    // Physical Device: Ganti dengan IP komputer Anda
    return 'http://10.0.2.2:8000/api';
  } else if (Platform.isWindows) {
    return 'http://localhost:8000/api';
  } else {
    // iOS
    return 'http://localhost:8000/api';
  }
}
```

### **Untuk Physical Device (Android/iOS)**

Jika menggunakan physical device, ganti base URL dengan IP komputer Anda:

```dart
// Contoh: IP komputer Anda adalah 192.168.1.100
return 'http://192.168.1.100:8000/api';
```

**Cara cek IP komputer:**
- Windows: `ipconfig` di Command Prompt
- Mac/Linux: `ifconfig` di Terminal

---

## 📝 **Contoh Implementasi di Screen**

### **Home Screen dengan Banners**

```dart
import 'package:flutter/material.dart';
import 'package:justus_group/services/api_service.dart';
import 'package:justus_group/models/banner.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Banner> banners = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBanners();
  }

  Future<void> loadBanners() async {
    try {
      setState(() => isLoading = true);
      final bannersData = await ApiService.getBanners();
      setState(() {
        banners = bannersData.map((json) => Banner.fromJson(json)).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      print('Error loading banners: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    return ListView.builder(
      itemCount: banners.length,
      itemBuilder: (context, index) {
        final banner = banners[index];
        return Image.network(banner.image);
      },
    );
  }
}
```

### **Rewards Screen**

```dart
import 'package:flutter/material.dart';
import 'package:justus_group/services/api_service.dart';
import 'package:justus_group/models/reward.dart';

class RewardsScreen extends StatefulWidget {
  @override
  _RewardsScreenState createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  List<Reward> rewards = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadRewards();
  }

  Future<void> loadRewards() async {
    try {
      setState(() => isLoading = true);
      final rewardsData = await ApiService.getRewards();
      setState(() {
        rewards = rewardsData.map((json) => Reward.fromJson(json)).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      print('Error loading rewards: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    return ListView.builder(
      itemCount: rewards.length,
      itemBuilder: (context, index) {
        final reward = rewards[index];
        return ListTile(
          leading: reward.image != null 
            ? Image.network(reward.image!) 
            : Icon(Icons.card_giftcard),
          title: Text(reward.itemName),
          subtitle: Text(reward.pointsDisplay),
        );
      },
    );
  }
}
```

---

## ⚠️ **Error Handling**

Semua method di `ApiService` sudah memiliki error handling. Pastikan untuk wrap dalam try-catch:

```dart
try {
  final data = await ApiService.getBrands();
  // Process data
} catch (e) {
  // Handle error
  print('Error: $e');
  // Show error message to user
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Failed to load data: $e')),
  );
}
```

---

## 🔐 **Authentication**

Untuk protected endpoints, pastikan user sudah login dan token tersimpan:

```dart
// Check if user is logged in
final isLoggedIn = await AuthService.isLoggedIn();
if (!isLoggedIn) {
  // Redirect to login
  return;
}

// Get token
final token = await AuthService.getUserToken();
if (token == null) {
  // Token not found
  return;
}

// Use token in API call
final result = await ApiService.registerDeviceToken(
  deviceToken: fcmToken,
  deviceType: 'android',
  authToken: token,
);
```

---

## ✅ **Checklist**

- [x] API Service sudah di-update dengan endpoint baru
- [x] Models sudah sesuai dengan response dari Laravel
- [x] Base URL sudah dikonfigurasi
- [x] Error handling sudah ada
- [x] Authentication support sudah ada
- [ ] Test koneksi ke Laravel API
- [ ] Test semua endpoints
- [ ] Implementasi di screens

---

## 🚀 **Next Steps**

1. **Test API Connection**
   - Pastikan Laravel server running di `http://localhost:8000`
   - Test endpoint dengan Postman/curl
   - Test dari Flutter app

2. **Update Screens**
   - Update screens yang menggunakan API
   - Pastikan menggunakan endpoint baru

3. **Implement Authentication**
   - Setup login flow
   - Save token setelah login
   - Register device token setelah login

4. **Error Handling**
   - Add user-friendly error messages
   - Handle network errors
   - Handle authentication errors

---

**Status: ✅ READY TO USE!** 🎉

