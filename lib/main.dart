import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/rewards_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/category_rewards_screen.dart';
import 'screens/brands_screen.dart';
import 'l10n/app_localizations.dart';
import 'services/language_service.dart';
import 'services/fcm_service.dart' show FCMService, firebaseMessagingBackgroundHandler;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  try {
    await Firebase.initializeApp()
        .timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            print('Firebase initialization timeout');
            throw TimeoutException('Firebase initialization timeout');
          },
        );
    print('Firebase initialized successfully');
    
    // Set up background message handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    
    // Initialize FCM Service in background (non-blocking)
    // Don't await - let it run in background so app can start
    FCMService.initialize().catchError((e) {
      print('FCM Service initialization error (non-blocking): $e');
      print('FCM notifications may not be available');
    });
  } catch (e) {
    print('Firebase initialization failed: $e');
    print('FCM notifications will not be available');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
  
  static _MyAppState? of(BuildContext context) => context.findAncestorStateOfType<_MyAppState>();
}

class _MyAppState extends State<MyApp> {
  Locale _locale = const Locale('id'); // Default: Indonesia
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  
  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }
  
  Future<void> _loadLanguage() async {
    final languageCode = await LanguageService.getCurrentLanguage();
    setState(() {
      _locale = Locale(languageCode);
    });
  }
  
  Future<void> setLocale(Locale locale) async {
    await LanguageService.setLanguage(locale.languageCode);
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Justus Group',
      debugShowCheckedModeBanner: false, // Hide DEBUG banner
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: scaffoldMessengerKey,
      locale: _locale,
      key: ValueKey(_locale), // Force rebuild when locale changes
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('id'), // Indonesia
        Locale('en'), // English
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
      routes: {
        '/welcome': (context) => const WelcomeScreen(),
        '/home': (context) => const HomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/rewards': (context) => const RewardsScreen(),
        '/categories': (context) => const CategoriesScreen(),
        '/brands': (context) => const BrandsScreen(),
      },
    );
  }
}

