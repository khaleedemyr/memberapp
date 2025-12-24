import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'welcome_screen.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginAndNavigate();
  }

  _checkLoginAndNavigate() async {
    await Future.delayed(const Duration(seconds: 3), () {});
    if (!mounted) return;
    
    final isLoggedIn = await AuthService.isLoggedIn();
    
    // If logged in, validate token with API
    if (isLoggedIn) {
      try {
        final token = await AuthService.getUserToken();
        if (token != null) {
          // Validate token by getting profile with timeout
          final profile = await ApiService.getProfile(authToken: token)
              .timeout(
                const Duration(seconds: 10),
                onTimeout: () {
                  throw TimeoutException('Connection timeout. Please check your internet connection.');
                },
              );
          
          if (profile['success'] == true) {
            // Token is valid, go to home
            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const HomeScreen(),
                ),
              );
            }
            return;
          }
        }
      } catch (e) {
        // Handle different types of errors
        print('Token validation error: $e');
        print('Error type: ${e.runtimeType}');
        
        // Check if it's a network/connection error
        final isNetworkError = e is SocketException || 
                              e is TimeoutException ||
                              e.toString().contains('Network error') ||
                              e.toString().contains('Connection') ||
                              e.toString().contains('Failed host lookup') ||
                              e.toString().contains('timeout');
        
        // Check if it's an authentication error (401)
        final isAuthError = e.toString().contains('401') ||
                           e.toString().contains('Authentication failed') ||
                           e.toString().contains('Unauthenticated');
        
        if (isAuthError) {
          // Token invalid or expired, clear login state
          print('Authentication failed - logging out');
          await AuthService.logout();
        } else if (isNetworkError) {
          // Network error - don't logout, just go to welcome screen
          // User can try again later when connection is available
          print('Network error - keeping login state, navigating to welcome');
        } else {
          // Other errors - clear login state to be safe
          print('Unknown error - logging out for safety');
          await AuthService.logout();
        }
      }
    }
    
    // Not logged in, token invalid, or network error - go to welcome
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const WelcomeScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo hitam
            Image.asset(
              'assets/images/logohitam.png',
              width: 300,
              height: 300,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                // Fallback jika logo tidak ditemukan
                return const Text(
                  'JUSTUS\nGROUP',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.2,
                  ),
                );
              },
            ),
            
            const SizedBox(height: 50),
            
            // Spinner loading
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 3,
            ),
            
            const SizedBox(height: 20),
            
            // Loading text
            const Text(
              'Loading...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
