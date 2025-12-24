import 'dart:async';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'api_service.dart';
import 'auth_service.dart';
import 'notification_service.dart';
import '../models/notification.dart' as notification_model;

class FCMService {
  static FirebaseMessaging? _messaging;
  static FlutterLocalNotificationsPlugin? _localNotifications;
  static String? _currentToken;
  static bool _isInitialized = false;

  /// Initialize FCM service
  static Future<void> initialize() async {
    if (_isInitialized) {
      print('FCM Service already initialized');
      return;
    }

    try {
      _messaging = FirebaseMessaging.instance;

      // Initialize local notifications
      _localNotifications = FlutterLocalNotificationsPlugin();
      
      // Android initialization
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      
      // iOS initialization
      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      
      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );
      
      await _localNotifications!.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          // Handle notification tap
          print('Notification tapped: ${response.payload}');
        },
      );

      // Request permission (required for iOS)
      print('Requesting notification permission...');
      NotificationSettings settings = await _messaging!.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      print('Notification permission status: ${settings.authorizationStatus}');
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('✅ User granted notification permission');
      } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
        print('⚠️ User granted provisional notification permission');
      } else {
        print('❌ User declined or has not accepted notification permission');
        print('⚠️ FCM token may not be available without permission');
        // Still try to get token, but notifications may not work
      }
      
      // For iOS, also check APNs token
      if (Platform.isIOS) {
        print('Platform: iOS - APNs token will be set automatically by AppDelegate when available');
        print('⚠️ Make sure APNs key is configured in Firebase Console for iOS push notifications');
      }

      // Get FCM token
      print('Getting FCM token...');
      await _getAndRegisterToken();

      // Listen for token refresh
      _messaging!.onTokenRefresh.listen((newToken) {
        print('FCM Token refreshed: ${newToken.substring(0, 20)}...');
        _currentToken = newToken;
        _registerTokenToBackend(newToken);
      });

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
        print('Received foreground message: ${message.messageId}');
        print('Message data: ${message.data}');
        print('Message notification: ${message.notification?.title}');
        
        // Save notification to local storage
        if (message.notification != null) {
          final notification = notification_model.Notification(
            id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
            type: message.data['type'],
            title: message.notification!.title ?? '',
            message: message.notification!.body ?? '',
            data: message.data.isNotEmpty ? message.data : null,
            createdAt: message.sentTime ?? DateTime.now(),
            isRead: false,
          );
          await NotificationService.saveNotification(notification);
        }
        
        // Show local notification when app is in foreground
        if (message.notification != null && _localNotifications != null) {
          await _showLocalNotification(message);
        }
      });

      // Handle background messages (when app is in background)
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
        print('Notification opened app: ${message.messageId}');
        print('Message data: ${message.data}');
        
        // Save notification to local storage if not already saved
        if (message.notification != null) {
          try {
            final notification = notification_model.Notification(
              id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
              type: message.data['type'],
              title: message.notification!.title ?? '',
              message: message.notification!.body ?? '',
              data: message.data.isNotEmpty ? message.data : null,
              createdAt: message.sentTime ?? DateTime.now(),
              isRead: false,
            );
            await NotificationService.saveNotification(notification);
          } catch (e) {
            print('Error saving notification when app opened: $e');
          }
        }
        
        // Handle navigation based on notification data
      });

      // Check if app was opened from a notification (when app was terminated)
      RemoteMessage? initialMessage = await _messaging!.getInitialMessage();
      if (initialMessage != null) {
        print('App opened from notification: ${initialMessage.messageId}');
        print('Message data: ${initialMessage.data}');
        
        // Save notification to local storage if not already saved
        if (initialMessage.notification != null) {
          try {
            final notification = notification_model.Notification(
              id: initialMessage.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
              type: initialMessage.data['type'],
              title: initialMessage.notification!.title ?? '',
              message: initialMessage.notification!.body ?? '',
              data: initialMessage.data.isNotEmpty ? initialMessage.data : null,
              createdAt: initialMessage.sentTime ?? DateTime.now(),
              isRead: false,
            );
            await NotificationService.saveNotification(notification);
          } catch (e) {
            print('Error saving notification when app opened from terminated state: $e');
          }
        }
        
        // Handle navigation based on notification data
      }

      _isInitialized = true;
      print('FCM Service initialized successfully');
    } catch (e) {
      print('Error initializing FCM Service: $e');
      // Don't throw, just log the error
      // App should still work without FCM
    }
  }

  /// Get FCM token and register to backend
  static Future<void> _getAndRegisterToken() async {
    try {
      if (_messaging == null) {
        print('❌ FCM Messaging not initialized');
        return;
      }

      // For iOS, wait for APNs token to be set first
      if (Platform.isIOS) {
        print('iOS detected - waiting for APNs token to be set...');
        
        // Wait a bit for AppDelegate to set APNs token
        await Future.delayed(const Duration(seconds: 2));
        
        // Try to get APNs token first (this helps ensure it's set)
        try {
          final apnsToken = await _messaging!.getAPNSToken();
          if (apnsToken != null) {
            print('✅ APNs token is available: ${apnsToken.substring(0, 20)}...');
          } else {
            print('⚠️ APNs token not yet available, will retry...');
            // Retry after another delay
            await Future.delayed(const Duration(seconds: 3));
          }
        } catch (e) {
          print('⚠️ Error getting APNs token: $e');
          print('Will retry getting FCM token anyway...');
        }
      }

      print('Requesting FCM token from Firebase...');
      
      // Retry mechanism for iOS (in case APNs token not set yet)
      String? token;
      int maxRetries = Platform.isIOS ? 5 : 1;
      int retryDelay = 2; // seconds
      
      for (int attempt = 1; attempt <= maxRetries; attempt++) {
        try {
          print('Attempt $attempt/$maxRetries to get FCM token...');
          
          token = await _messaging!.getToken()
              .timeout(
                const Duration(seconds: 10),
                onTimeout: () {
                  print('⚠️ FCM token retrieval timeout (attempt $attempt)');
                  return null;
                },
              );

          if (token != null && token.isNotEmpty) {
            print('✅ FCM Token obtained: ${token.substring(0, 20)}... (length: ${token.length})');
            break; // Success, exit retry loop
          }
        } catch (e) {
          print('⚠️ Error getting FCM token (attempt $attempt): $e');
          
          // Check if it's APNs token not set error
          if (e.toString().contains('apns-token-not-set') && attempt < maxRetries) {
            print('APNs token not set yet, waiting ${retryDelay}s before retry...');
            await Future.delayed(Duration(seconds: retryDelay));
            retryDelay += 1; // Increase delay for next retry
            continue;
          } else {
            // Other error or max retries reached
            rethrow;
          }
        }
        
        // If token is null and not last attempt, wait before retry
        if (token == null && attempt < maxRetries) {
          print('Token is null, waiting ${retryDelay}s before retry...');
          await Future.delayed(Duration(seconds: retryDelay));
          retryDelay += 1;
        }
      }

      if (token != null && token.isNotEmpty) {
        _currentToken = token;
        
        // Validate token format
        if (token.length < 50) {
          print('⚠️ Warning: Token seems too short (${token.length} chars). Expected 150+ characters.');
        }
        if (token.startsWith('test_') || token.startsWith('test_device_')) {
          print('⚠️ Warning: Token appears to be a test token. This will be rejected by backend.');
        }
        
        // Register token to backend
        print('Registering token to backend...');
        await _registerTokenToBackend(token);
      } else {
        print('❌ Failed to get FCM token after $maxRetries attempts');
        print('Possible causes:');
        print('1. APNs token not set (iOS) - check AppDelegate.swift');
        print('2. APNs key not configured in Firebase Console');
        print('3. Permission not granted');
        print('4. Network connection issue');
      }
    } catch (e) {
      print('❌ Error getting FCM token: $e');
      print('Error type: ${e.runtimeType}');
      print('Stack trace: ${StackTrace.current}');
    }
  }

  /// Register FCM token to backend
  static Future<void> _registerTokenToBackend(String fcmToken) async {
    print('=== _registerTokenToBackend() called ===');
    print('Token length: ${fcmToken.length}');
    print('Token preview: ${fcmToken.substring(0, 20)}...');
    
    try {
      // Check if user is logged in
      final isLoggedIn = await AuthService.isLoggedIn();
      print('User logged in: $isLoggedIn');
      
      if (!isLoggedIn) {
        print('❌ User not logged in, skipping token registration');
        return;
      }

      final authToken = await AuthService.getUserToken();
      if (authToken == null || authToken.isEmpty) {
        print('❌ No auth token available, skipping token registration');
        return;
      }
      
      print('✅ Auth token available: ${authToken.substring(0, 20)}...');

      // Get device info with timeout
      String deviceType = 'android';
      String? deviceId;
      String? appVersion;

      try {
        print('Getting device info...');
        if (Platform.isAndroid) {
          deviceType = 'android';
          final deviceInfo = DeviceInfoPlugin();
          final androidInfo = await deviceInfo.androidInfo
              .timeout(const Duration(seconds: 5));
          deviceId = androidInfo.id;
          print('✅ Android device ID: ${deviceId?.substring(0, 20)}...');
        } else if (Platform.isIOS) {
          deviceType = 'ios';
          final deviceInfo = DeviceInfoPlugin();
          final iosInfo = await deviceInfo.iosInfo
              .timeout(const Duration(seconds: 5));
          deviceId = iosInfo.identifierForVendor;
          print('✅ iOS device ID: ${deviceId?.substring(0, 20)}...');
        }

        final packageInfo = await PackageInfo.fromPlatform()
            .timeout(const Duration(seconds: 5));
        appVersion = packageInfo.version;
        print('✅ App version: $appVersion');
      } catch (e) {
        print('⚠️ Error getting device info: $e');
        print('Continuing with default values...');
      }

      print('Calling API to register device token...');
      print('Device type: $deviceType');
      print('Device ID: ${deviceId ?? "null"}');
      print('App version: ${appVersion ?? "null"}');

      // Register token to backend with timeout
      final response = await ApiService.registerDeviceToken(
        deviceToken: fcmToken,
        deviceType: deviceType,
        deviceId: deviceId,
        appVersion: appVersion,
        authToken: authToken,
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          print('❌ Token registration API timeout after 15 seconds');
          return {'success': false, 'message': 'Timeout'};
        },
      );

      print('API Response: ${response.toString()}');

      if (response['success'] == true) {
        print('✅ FCM token registered successfully to backend');
        print('Response data: ${response['data']}');
      } else {
        print('❌ Failed to register FCM token: ${response['message'] ?? 'Unknown error'}');
        print('Full response: $response');
      }
    } catch (e) {
      print('❌ Error registering FCM token to backend: $e');
      print('Error type: ${e.runtimeType}');
      print('Stack trace: ${StackTrace.current}');
      // Don't throw, just log the error
    }
  }

  /// Manually register token (call this after login)
  static Future<void> registerToken() async {
    print('=== FCM registerToken() called ===');
    print('Platform: ${Platform.isIOS ? "iOS" : "Android"}');
    
    // Check if FCM is initialized
    if (!_isInitialized || _messaging == null) {
      print('❌ FCM Service not initialized. Firebase may not be setup correctly.');
      print('Please ensure GoogleService-Info.plist is in ios/Runner/ for iOS');
      print('or google-services.json is in android/app/ for Android');
      return;
    }

    print('✅ FCM Service is initialized');
    print('Current token: ${_currentToken != null ? "${_currentToken!.substring(0, 20)}..." : "null"}');

    if (_currentToken != null && _currentToken!.isNotEmpty) {
      print('Using existing token to register...');
      await _registerTokenToBackend(_currentToken!);
    } else {
      print('No existing token, getting new token...');
      await _getAndRegisterToken();
    }
  }

  /// Unregister token (call this on logout)
  static Future<void> unregisterToken() async {
    try {
      if (_currentToken == null || _currentToken!.isEmpty) {
        print('No FCM token to unregister');
        return;
      }

      final authToken = await AuthService.getUserToken();
      if (authToken == null || authToken.isEmpty) {
        print('No auth token available, skipping token unregistration');
        return;
      }

      await ApiService.unregisterDeviceToken(
        deviceToken: _currentToken!,
        authToken: authToken,
      );

      print('FCM token unregistered successfully');
      _currentToken = null;
    } catch (e) {
      print('Error unregistering FCM token: $e');
    }
  }

  /// Get current FCM token
  static String? getCurrentToken() {
    return _currentToken;
  }

  /// Check if FCM is initialized
  static bool get isInitialized => _isInitialized;

  /// Show local notification for foreground messages
  static Future<void> _showLocalNotification(RemoteMessage message) async {
    if (_localNotifications == null) return;

    final notification = message.notification;
    if (notification == null) return;

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'fcm_channel',
      'FCM Notifications',
      channelDescription: 'Notifications from Firebase Cloud Messaging',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/ic_launcher', // Use app icon for notifications
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _localNotifications!.show(
      message.hashCode,
      notification.title ?? 'Notification',
      notification.body ?? '',
      platformChannelSpecifics,
      payload: message.data.toString(),
    );
  }
}

/// Top-level function for handling background messages
/// This must be a top-level function, not a class method
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling background message: ${message.messageId}');
  print('Message data: ${message.data}');
  print('Message notification: ${message.notification?.title}');
  
  // Save notification to local storage
  if (message.notification != null) {
    try {
      // Use NotificationService which handles the model internally
      // We'll create a simple map representation and let NotificationService handle it
      final notificationData = {
        'id': message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        'type': message.data['type'],
        'title': message.notification!.title ?? '',
        'message': message.notification!.body ?? '',
        'data': message.data.isNotEmpty ? message.data : null,
        'created_at': (message.sentTime ?? DateTime.now()).toIso8601String(),
        'is_read': false,
      };
      
      // Import the model at top level for background handler
      final notification = notification_model.Notification.fromJson(notificationData);
      await NotificationService.saveNotification(notification);
      print('Background notification saved to local storage');
    } catch (e) {
      print('Error saving background notification: $e');
    }
  }
}

