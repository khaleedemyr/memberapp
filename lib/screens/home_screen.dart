import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter_svg/flutter_svg.dart'; // Added for SVG support
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/fcm_service.dart';
import '../services/notification_service.dart';
import 'notifications_screen.dart';
import '../models/banner.dart' as banner_model;
import '../models/reward.dart' as reward_model;
import '../models/challenge.dart' as challenge_model;
import '../l10n/app_localizations.dart';
import 'all_rewards_screen.dart';
import 'rewards_screen.dart';
import 'profile_screen.dart';
import 'whats_on_screen.dart';
import 'brands_screen.dart';
import 'welcome_screen.dart';
import 'challenge_detail_screen.dart';
import 'all_challenges_screen.dart';
import 'reward_detail_screen.dart';
import '../widgets/update_modal.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin, WidgetsBindingObserver {
  int _selectedIndex = 2; // REWARD tab is selected by default
  int _currentBannerIndex = 0; // For banner slider
  int _currentRewardIndex = 0; // For reward slider
  int _currentChallengeIndex = 0; // For challenge slider
  late PageController _bannerController;
  late PageController _rewardController;
  late PageController _challengeController;
  Timer? _bannerTimer;
  Timer? _rewardTimer;
  Timer? _challengeTimer;
  late AnimationController _rewardAnimationController;
  late Animation<double> _rewardBounceAnimation;

  // Banner data from API
  List<banner_model.Banner> _bannerData = [];
  bool _isLoadingBanners = true;

  // Reward data from API
  List<reward_model.Reward> _rewardData = [];
  bool _isLoadingRewards = true;

  // Challenge data from API
  List<challenge_model.Challenge> _challengeData = [];
  bool _isLoadingChallenges = true;

  // User/Member data
  Map<String, dynamic>? _memberData;
  bool _isLoadingMember = true;

  // Notification unread count
  int _unreadNotificationCount = 0;

  // App version check
  bool _showUpdateModal = false;
  Map<String, dynamic>? _updateInfo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bannerController = PageController();
    _rewardController = PageController();
    _challengeController = PageController();
    
    // Initialize reward animation
    _rewardAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _rewardBounceAnimation = Tween<double>(
      begin: 0.0,
      end: -15.0,
    ).animate(CurvedAnimation(
      parent: _rewardAnimationController,
      curve: Curves.easeInOut,
    ));
    _rewardAnimationController.repeat(reverse: true);
    
    // Check auth and load data
    _checkAuthAndLoadData();
    
    // Load unread notification count
    _loadUnreadNotificationCount();
    
    // Check app version for update
    _checkAppVersion();
    
    // Periodically refresh unread count
    Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) {
        _loadUnreadNotificationCount();
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _checkAuthAndLoadData() async {
    // Check if user is logged in
    final isLoggedIn = await AuthService.isLoggedIn();
    if (!isLoggedIn) {
      // Not logged in, redirect to welcome
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const WelcomeScreen(),
          ),
        );
      }
      return;
    }

    // User is logged in, register device token and load data
    // Load member profile first to ensure data is available
    await _loadMemberProfile();
    _registerDeviceToken();
    _loadBanners();
    _loadRewards();
    _loadChallenges();
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload member profile when screen becomes visible again
    // This ensures points are updated after claiming rewards
    if (!_isLoadingMember) {
      _loadMemberProfile();
    }
  }

  // Override to refresh member data when screen becomes visible again
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_isLoadingMember) {
      // Refresh member profile when app resumes (e.g., after claiming reward in another screen)
      _loadMemberProfile();
      // Also refresh unread notification count
      _loadUnreadNotificationCount();
    }
  }

  // Load unread notification count
  Future<void> _loadUnreadNotificationCount() async {
    try {
      final count = await NotificationService.getUnreadCount();
      if (mounted) {
        setState(() {
          _unreadNotificationCount = count;
        });
      }
    } catch (e) {
      print('Error loading unread notification count: $e');
    }
  }

  // Check app version for update
  Future<void> _checkAppVersion() async {
    try {
      print('[VERSION_CHECK] Starting app version check...');
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      final platform = Platform.isAndroid ? 'android' : (Platform.isIOS ? 'ios' : 'unknown');

      print('[VERSION_CHECK] Current version: $currentVersion, Platform: $platform');

      if (platform == 'unknown') {
        print('[VERSION_CHECK] Unknown platform, skipping version check');
        return;
      }

      final versionInfo = await ApiService.checkAppVersion(
        currentVersion: currentVersion,
        platform: platform,
      );

      print('[VERSION_CHECK] Version info received: $versionInfo');

      if (versionInfo != null) {
        print('[VERSION_CHECK] needs_update: ${versionInfo['needs_update']}, force_update: ${versionInfo['force_update']}');
        
        if (versionInfo['needs_update'] == true) {
          print('[VERSION_CHECK] Update needed! Showing modal...');
          if (mounted) {
            setState(() {
              _updateInfo = versionInfo;
              _showUpdateModal = true;
            });
            // Wait for next frame to ensure context is ready
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _showUpdateModalDialog();
              }
            });
          } else {
            print('[VERSION_CHECK] Widget not mounted, cannot show modal');
          }
        } else {
          print('[VERSION_CHECK] No update needed');
        }
      } else {
        print('[VERSION_CHECK] Version info is null - API call may have failed');
      }
    } catch (e, stackTrace) {
      print('[VERSION_CHECK] Error checking app version: $e');
      print('[VERSION_CHECK] Stack trace: $stackTrace');
      // Don't show error to user, just log it
    }
  }

  // Show update modal dialog
  void _showUpdateModalDialog() {
    print('[VERSION_CHECK] _showUpdateModalDialog called');
    print('[VERSION_CHECK] _updateInfo: $_updateInfo');
    print('[VERSION_CHECK] _showUpdateModal: $_showUpdateModal');
    
    if (_updateInfo == null || !_showUpdateModal) {
      print('[VERSION_CHECK] Cannot show modal - _updateInfo is null or _showUpdateModal is false');
      return;
    }

    print('[VERSION_CHECK] Showing update modal dialog...');
    showDialog(
      context: context,
      barrierDismissible: !(_updateInfo!['force_update'] ?? false), // Can't dismiss if force update
      builder: (BuildContext context) {
        print('[VERSION_CHECK] Building UpdateModal widget');
        return UpdateModal(
          needsUpdate: _updateInfo!['needs_update'] ?? false,
          currentVersion: _updateInfo!['current_version'] ?? '1.0.0',
          latestVersion: _updateInfo!['latest_version'] ?? '1.0.0',
          storeUrl: _updateInfo!['store_url'] ?? '',
          forceUpdate: _updateInfo!['force_update'] ?? false,
          updateMessage: _updateInfo!['update_message'] ?? 'A new version of the app is available. Please update to continue.',
          whatsNew: _updateInfo!['whats_new'],
        );
      },
    ).then((_) {
      print('[VERSION_CHECK] Update modal dialog closed');
      // When dialog is closed, reset state
      if (mounted) {
        setState(() {
          _showUpdateModal = false;
        });
      }
    }).catchError((error) {
      print('[VERSION_CHECK] Error showing update modal: $error');
    });
  }

  // Load member profile from API
  Future<void> _loadMemberProfile() async {
    try {
      final token = await AuthService.getUserToken();
      if (token == null) {
        print('No token found, redirecting to login...');
        setState(() {
          _isLoadingMember = false;
        });
        // Redirect to login if no token
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const WelcomeScreen(),
            ),
          );
        }
        return;
      }

      print('Token retrieved, length: ${token.length}');
      print('Token (first 30 chars): ${token.substring(0, token.length > 30 ? 30 : token.length)}...');
      
      final profile = await ApiService.getProfile(authToken: token);
      print('Profile API Response: ${profile.toString()}');
      if (profile['success'] == true && profile['data'] != null) {
        print('Member data loaded: ${profile['data']?['nama_lengkap']}');
        setState(() {
          _memberData = profile['data'];
          _isLoadingMember = false;
        });
      } else {
        print('Profile API returned success=false or data is null');
        setState(() {
          _isLoadingMember = false;
        });
      }
    } catch (e) {
      print('Error loading member profile: $e');
      print('Error details: ${e.toString()}');
      
      // If 401 error, token is invalid - logout and redirect to login
      if (e.toString().contains('401') || e.toString().contains('Unauthenticated') || e.toString().contains('Authentication failed')) {
        print('Token invalid or expired, logging out...');
        await AuthService.logout();
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const WelcomeScreen(),
            ),
          );
        }
        return;
      }
      
      setState(() {
        _isLoadingMember = false;
      });
    }
  }

  Future<void> _registerDeviceToken() async {
    try {
      // Use FCM Service to register token
      // FCM Service will handle getting token and registering to backend
      // If Firebase is not initialized, this will fail gracefully without using test token
      await FCMService.registerToken();
    } catch (e) {
      print('Error registering device token: $e');
      // Don't show error to user, just log it
      // If FCM is not initialized or Firebase is not setup, token won't be registered
      // This is expected behavior - user needs to setup Firebase first (google-services.json)
    }
  }
  
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bannerController.dispose();
    _rewardController.dispose();
    _challengeController.dispose();
    _bannerTimer?.cancel();
    _rewardTimer?.cancel();
    _challengeTimer?.cancel();
    _rewardAnimationController.dispose();
    super.dispose();
  }

  // Load banners from API with caching
  Future<void> _loadBanners() async {
    try {
      // Try to load from cache first
      final prefs = await SharedPreferences.getInstance();
      final cachedBannersJson = prefs.getString('cached_banners');
      final cachedBannersTimestamp = prefs.getInt('cached_banners_timestamp');
      final cachedBannersHash = prefs.getString('cached_banners_hash');
      
      // Load cached data if available and less than 1 hour old
      if (cachedBannersJson != null && cachedBannersTimestamp != null) {
        final now = DateTime.now().millisecondsSinceEpoch;
        final cacheAge = now - cachedBannersTimestamp;
        const oneHour = 60 * 60 * 1000; // 1 hour in milliseconds
        
        if (cacheAge < oneHour) {
          try {
            final cachedBanners = json.decode(cachedBannersJson) as List;
            final bannersList = cachedBanners.map((json) => banner_model.Banner.fromJson(json)).toList();
            
            if (mounted) {
              setState(() {
                _bannerData = bannersList;
                _isLoadingBanners = false;
              });
              if (_bannerData.isNotEmpty) {
                _startBannerTimer();
              }
            }
            
            // Check for updates in background (non-blocking)
            _checkBannerUpdates(cachedBannersHash);
            return;
          } catch (e) {
            print('Error loading cached banners: $e');
            // Continue to load from API if cache is corrupted
          }
        }
      }
      
      // Load from API
      final bannersData = await ApiService.getBanners();
      if (!mounted) return;
      
      // Calculate hash of new data to detect changes
      final bannersJson = json.encode(bannersData);
      final newHash = bannersJson.hashCode.toString();
      
      // Only update if data has changed
      if (cachedBannersHash != newHash) {
        // Save to cache
        await prefs.setString('cached_banners', bannersJson);
        await prefs.setInt('cached_banners_timestamp', DateTime.now().millisecondsSinceEpoch);
        await prefs.setString('cached_banners_hash', newHash);
      }
      
      setState(() {
        _bannerData = bannersData.map((json) => banner_model.Banner.fromJson(json)).toList();
        _isLoadingBanners = false;
      });
      if (_bannerData.isNotEmpty && mounted) {
        _startBannerTimer();
      }
    } catch (e) {
      print('Error loading banners: $e');
      
      // Try to load from cache as fallback
      try {
        final prefs = await SharedPreferences.getInstance();
        final cachedBannersJson = prefs.getString('cached_banners');
        if (cachedBannersJson != null) {
          final cachedBanners = json.decode(cachedBannersJson) as List;
          final bannersList = cachedBanners.map((json) => banner_model.Banner.fromJson(json)).toList();
          if (mounted) {
            setState(() {
              _bannerData = bannersList;
              _isLoadingBanners = false;
            });
            if (_bannerData.isNotEmpty) {
              _startBannerTimer();
            }
          }
          return;
        }
      } catch (cacheError) {
        print('Error loading from cache: $cacheError');
      }
      
      if (!mounted) return;
      setState(() {
        _isLoadingBanners = false;
      });
    }
  }
  
  // Check for banner updates in background
  Future<void> _checkBannerUpdates(String? cachedHash) async {
    try {
      final bannersData = await ApiService.getBanners();
      final bannersJson = json.encode(bannersData);
      final newHash = bannersJson.hashCode.toString();
      
      // Only update if data has changed
      if (cachedHash != newHash) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_banners', bannersJson);
        await prefs.setInt('cached_banners_timestamp', DateTime.now().millisecondsSinceEpoch);
        await prefs.setString('cached_banners_hash', newHash);
        
        // Update UI if mounted
        if (mounted) {
          setState(() {
            _bannerData = bannersData.map((json) => banner_model.Banner.fromJson(json)).toList();
          });
          if (_bannerData.isNotEmpty) {
            _startBannerTimer();
          }
        }
      }
    } catch (e) {
      print('Error checking banner updates: $e');
      // Silent fail - don't show error to user
    }
  }

  // Load rewards from API
  Future<void> _loadRewards() async {
    try {
      // Get auth token for authenticated request
      final token = await AuthService.getUserToken();
      // Use screen=home to get all rewards (not filtered)
      final rewardsData = await ApiService.getRewards(authToken: token, screen: 'home');
      if (!mounted) return;
      setState(() {
        // Handle both List and Map return types
        if (rewardsData is List) {
        _rewardData = rewardsData.map((json) => reward_model.Reward.fromJson(json)).toList();
        } else if (rewardsData is Map) {
          // If API returns grouped structure, combine all
          final allRewards = <Map<String, dynamic>>[];
          if (rewardsData['challenge_rewards'] != null) {
            allRewards.addAll(List<Map<String, dynamic>>.from(rewardsData['challenge_rewards']));
          }
          if (rewardsData['redeemable_rewards'] != null) {
            allRewards.addAll(List<Map<String, dynamic>>.from(rewardsData['redeemable_rewards']));
          }
          _rewardData = allRewards.map((json) => reward_model.Reward.fromJson(json)).toList();
        } else {
          _rewardData = [];
        }
        _isLoadingRewards = false;
      });
      if (_rewardData.isNotEmpty && mounted) {
        _startRewardTimer();
      }
    } catch (e) {
      print('Error loading rewards: $e');
      if (!mounted) return;
      setState(() {
        _isLoadingRewards = false;
      });
    }
  }

  // Load challenges from API
  Future<void> _loadChallenges() async {
    try {
      print('Loading challenges from API...');
      final challengesData = await ApiService.getChallenges();
      print('Challenges data received: ${challengesData.length} items');
      if (challengesData.isNotEmpty) {
        print('First challenge: ${challengesData[0]}');
      }
      if (!mounted) return;
      setState(() {
        _challengeData = challengesData.map((json) => challenge_model.Challenge.fromJson(json)).toList();
        _isLoadingChallenges = false;
      });
      print('Challenges loaded: ${_challengeData.length}');
      if (_challengeData.isNotEmpty && mounted) {
        _startChallengeTimer();
      }
    } catch (e) {
      print('Error loading challenges: $e');
      if (!mounted) return;
      setState(() {
        _isLoadingChallenges = false;
      });
    }
  }

  void _startBannerTimer() {
    _bannerTimer?.cancel();
    if (!mounted || _bannerData.isEmpty) return;
    _bannerTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_bannerController.hasClients && _bannerData.isNotEmpty) {
        int nextIndex = (_currentBannerIndex + 1) % _bannerData.length;
        _bannerController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _startRewardTimer() {
    _rewardTimer?.cancel();
    if (!mounted || _rewardData.isEmpty) return;
    _rewardTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_rewardController.hasClients && _rewardData.isNotEmpty) {
        int nextIndex = (_currentRewardIndex + 1) % ((_rewardData.length / 2).ceil());
        _rewardController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _startChallengeTimer() {
    _challengeTimer?.cancel();
    if (!mounted || _challengeData.isEmpty) return;
    _challengeTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_challengeController.hasClients && _challengeData.isNotEmpty) {
        int nextIndex = (_currentChallengeIndex + 1) % _challengeData.length;
        _challengeController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  // Format points with thousand separator
  String _formatPoints(int points) {
    if (points >= 1000) {
      return points.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      );
    }
    return points.toString();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryYellow = Color(0xFFFFD700); // #FFD700

        return Scaffold(
          backgroundColor: Colors.white, // White background for main content
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(160.0),
        child: Container(
          decoration: BoxDecoration(
            color: primaryYellow, // Background kuning
          ),
          clipBehavior: Clip.hardEdge,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // Background Image
              Positioned.fill(
                child: Image.asset(
                  'assets/images/headernew.jpg',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
              // Content
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left side: Logo and Member Info
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ProfileScreen(),
                              ),
                            ).then((_) {
                              _loadMemberProfile();
                            });
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // JUSTUS GROUP Logo
                              Image.asset(
                                'assets/images/logohitam.png',
                                height: 65,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return const SizedBox(height: 65);
                                },
                              ),
                              const SizedBox(height: 10),
                              // Member Name
                              Text(
                                _isLoadingMember
                                    ? (AppLocalizations.of(context)?.loading ?? 'Loading...')
                                    : (_memberData?['nama_lengkap'] ?? 'Member').toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  letterSpacing: 0.5,
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              // JUST-POINT label
                              Text(
                                AppLocalizations.of(context)?.justPoint ?? 'JUST-POINT',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                  height: 1.0,
                                ),
                              ),
                              const SizedBox(height: 2),
                              // Points
                              Text(
                                _isLoadingMember
                                    ? '...'
                                    : _formatPoints(_memberData?['just_points'] ?? 0),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 24,
                                  letterSpacing: 0.5,
                                  height: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Right side: Profile Photo
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ProfileScreen(),
                            ),
                          ).then((_) {
                            _loadMemberProfile();
                          });
                        },
                        child: Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: primaryYellow,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 2),
                          ),
                          child: ClipOval(
                            clipBehavior: Clip.hardEdge,
                            child: _isLoadingMember
                                ? Container(
                                    color: primaryYellow,
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                                      ),
                                    ),
                                  )
                                : _memberData?['photo'] != null && _memberData!['photo'].toString().isNotEmpty
                                    ? Image.network(
                                        _memberData!['photo'],
                                        width: 90,
                                        height: 90,
                                        fit: BoxFit.cover,
                                        loadingBuilder: (context, child, loadingProgress) {
                                          if (loadingProgress == null) return child;
                                          return Container(
                                            color: primaryYellow,
                                            child: const Center(
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                                              ),
                                            ),
                                          );
                                        },
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            color: primaryYellow,
                                            child: const Icon(
                                              Icons.person,
                                              color: Colors.black,
                                              size: 50,
                                            ),
                                          );
                                        },
                                      )
                                    : Container(
                                        color: primaryYellow,
                                        child: const Icon(
                                          Icons.person,
                                          color: Colors.black,
                                          size: 50,
                                        ),
                                      ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.jpg',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          // Content
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            // Banner Slider Section
            Container(
              height: 280,
              color: Colors.white,
              child: _isLoadingBanners
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : _bannerData.isEmpty
                      ? const Center(
                          child: Text(
                            'No banners available',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : Stack(
                          children: [
                            // Banner Slider - Full Width
                            PageView.builder(
                              controller: _bannerController,
                              onPageChanged: (index) {
                                setState(() {
                                  _currentBannerIndex = index;
                                });
                              },
                              itemCount: _bannerData.length,
                              itemBuilder: (context, index) {
                                final banner = _bannerData[index];
                                return GestureDetector(
                                  onTap: () {
                                    _showBannerDetail(banner);
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    height: 280,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[300],
                                    ),
                                    child: banner.image != null && banner.image!.isNotEmpty
                                        ? Image.network(
                                            banner.image!,
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            height: 280,
                                            loadingBuilder: (context, child, loadingProgress) {
                                              if (loadingProgress == null) return child;
                                              return const Center(
                                                child: CircularProgressIndicator(),
                                              );
                                            },
                                            errorBuilder: (context, error, stackTrace) {
                                              return Container(
                                                width: double.infinity,
                                                height: 280,
                                                color: Colors.grey[200],
                                                child: const Center(
                                                  child: Column(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      Icon(Icons.image_not_supported, color: Colors.grey, size: 50),
                                                      SizedBox(height: 10),
                                                      Text(
                                                        'Banner\nImage',
                                                        textAlign: TextAlign.center,
                                                        style: TextStyle(
                                                          color: Colors.grey,
                                                          fontSize: 12,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          )
                                        : Container(
                                            width: double.infinity,
                                            height: 280,
                                            color: Colors.grey[200],
                                            child: const Center(
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Icon(Icons.image_not_supported, color: Colors.grey, size: 50),
                                                  SizedBox(height: 10),
                                                  Text(
                                                    'Banner\nImage',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      color: Colors.grey,
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                  ),
                                );
                              },
                            ),
                            // Dot Indicators
                            if (_bannerData.isNotEmpty)
                              Positioned(
                                bottom: 16,
                                left: 0,
                                right: 0,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    _bannerData.length,
                                    (index) => Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      width: _currentBannerIndex == index ? 12 : 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: _currentBannerIndex == index 
                                            ? primaryYellow 
                                            : Colors.white.withOpacity(0.5),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
            ),
            const SizedBox(height: 8),

            // Just Reward Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)?.justReward ?? 'JUST REWARD',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AllRewardsScreen(),
                        ),
                      );
                    },
                    child: Text(
                      AppLocalizations.of(context)?.seeAll ?? 'SEE ALL',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            // Reward Slider - Multiple Cards View
            SizedBox(
              height: 210, // Height sesuai dengan card height (ditambah untuk menghindari overflow)
              child: _isLoadingRewards
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : _rewardData.isEmpty
                      ? Center(
                          child: Text(
                            AppLocalizations.of(context)?.noRewardsAvailable ?? 'No rewards available',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        )
                      : Stack(
                          children: [
                            PageView.builder(
                              controller: _rewardController,
                              onPageChanged: (index) {
                                setState(() {
                                  _currentRewardIndex = index;
                                });
                              },
                              itemCount: (_rewardData.length / 2).ceil(), // Calculate pages for 2 cards each
                              itemBuilder: (context, pageIndex) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: List.generate(2, (cardIndex) {
                                      int dataIndex = (pageIndex * 2) + cardIndex;
                                      if (dataIndex >= _rewardData.length) {
                                        return const Expanded(child: SizedBox()); // Empty space for last card
                                      }
                                      final reward = _rewardData[dataIndex];
                                      return Expanded(child: _buildRewardCard(reward));
                                    }),
                                  ),
                                );
                              },
                            ),
                            // Dot Indicators for Reward
                            if (_rewardData.isNotEmpty)
                              Positioned(
                                bottom: 8,
                                left: 0,
                                right: 0,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    (_rewardData.length / 2).ceil(),
                                    (index) => Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 3),
                                      width: _currentRewardIndex == index ? 10 : 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: _currentRewardIndex == index
                                            ? primaryYellow
                                            : Colors.white.withOpacity(0.5),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
            ),
            const SizedBox(height: 8),

            // Challenges Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)?.challenges ?? 'CHALLENGES',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AllChallengesScreen(),
                        ),
                      );
                    },
                    child: Text(
                      AppLocalizations.of(context)?.seeAll ?? 'SEE ALL',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            // Challenge Slider
            SizedBox(
              height: 120,
              child: _isLoadingChallenges
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : _challengeData.isEmpty
                        ? Center(
                          child: Text(
                            AppLocalizations.of(context)?.noChallengesAvailable ?? 'No challenges available',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : Stack(
                          children: [
                            PageView.builder(
                              controller: _challengeController,
                              onPageChanged: (index) {
                                setState(() {
                                  _currentChallengeIndex = index;
                                });
                              },
                              itemCount: _challengeData.length,
                              itemBuilder: (context, index) {
                                final challenge = _challengeData[index];
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ChallengeDetailScreen(challengeId: challenge.id),
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                    child: Container(
                                      width: double.infinity,
                                      height: 120,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[300],
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: challenge.image != null && challenge.image!.isNotEmpty
                                          ? ClipRRect(
                                              borderRadius: BorderRadius.circular(10),
                                              child: CachedNetworkImage(
                                                imageUrl: challenge.image!,
                                                fit: BoxFit.cover,
                                                width: double.infinity,
                                                height: 120,
                                                placeholder: (context, url) => Container(
                                                  width: double.infinity,
                                                  height: 120,
                                                  color: Colors.grey[200],
                                                  child: const Center(
                                                    child: CircularProgressIndicator(),
                                                  ),
                                                ),
                                                errorWidget: (context, url, error) => Container(
                                                  width: double.infinity,
                                                  height: 120,
                                                  color: Colors.grey[200],
                                                  child: const Center(
                                                    child: Column(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        Icon(Icons.image_not_supported, color: Colors.grey, size: 40),
                                                        SizedBox(height: 8),
                                                        Text(
                                                          'Challenge\nImage',
                                                          textAlign: TextAlign.center,
                                                          style: TextStyle(
                                                            color: Colors.grey,
                                                            fontSize: 12,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            )
                                          : Container(
                                              width: double.infinity,
                                              height: 120,
                                              color: Colors.grey[200],
                                              child: const Center(
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Icon(Icons.image_not_supported, color: Colors.grey, size: 40),
                                                    SizedBox(height: 8),
                                                    Text(
                                                      'Challenge\nImage',
                                                      textAlign: TextAlign.center,
                                                      style: TextStyle(
                                                        color: Colors.grey,
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            // Dot Indicators for Challenge
                            if (_challengeData.isNotEmpty)
                              Positioned(
                                bottom: 8,
                                left: 0,
                                right: 0,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    _challengeData.length,
                                    (index) => Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 3),
                                      width: _currentChallengeIndex == index ? 10 : 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: _currentChallengeIndex == index 
                                            ? primaryYellow 
                                            : Colors.white.withOpacity(0.5),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                ],
              ),
            ),
            const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 70,
          color: primaryYellow,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Background Image
              Positioned.fill(
                child: Image.asset(
                  'assets/images/footer.jpg',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildBottomNavItem(Icons.home, AppLocalizations.of(context)?.home ?? 'HOME', 0),
                  _buildBottomNavItem(Icons.store, AppLocalizations.of(context)?.brand ?? 'BRAND', 1),
                  const SizedBox(width: 60), // Space for floating REWARD button
                  _buildBottomNavItem(Icons.calendar_today, AppLocalizations.of(context)?.whatsOn ?? 'WHAT\'S ON', 3),
                  _buildBottomNavItem(Icons.notifications, AppLocalizations.of(context)?.notif ?? 'NOTIF', 4),
                ],
              ),
              // Floating REWARD button
              Positioned(
                left: 0,
                right: 0,
                top: -25,
                child: Center(
                  child: _buildFloatingRewardButton(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRewardCard(reward_model.Reward reward) {
    const Color primaryYellow = Color(0xFFFFD700);
    
    return Expanded(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RewardDetailScreen(reward: reward),
            ),
          );
        },
        child: Container(
        height: 210, // Fixed height untuk semua card (ditambah sedikit untuk menghindari overflow)
        margin: const EdgeInsets.symmetric(horizontal: 4.0), // Spacing antara cards
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            // Area gambar - fixed height untuk semua kartu
            Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: 120, // Fixed height untuk gambar
                  child: reward.image != null && reward.image!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: reward.image!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 120,
                          placeholder: (context, url) => Container(
                            width: double.infinity,
                            height: 120,
                            color: Colors.grey[200],
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            width: double.infinity,
                            height: 120,
                            color: Colors.grey[200],
                            child: const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.restaurant_menu, color: Colors.grey, size: 30),
                                  SizedBox(height: 2),
                                  Text(
                                    'Food Image',
                                    style: TextStyle(color: Colors.grey, fontSize: 9),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : Container(
                          width: double.infinity,
                          height: 120,
                          color: Colors.grey[200],
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.restaurant_menu, color: Colors.grey, size: 30),
                                SizedBox(height: 2),
                                Text(
                                  'Food Image',
                                  style: TextStyle(color: Colors.grey, fontSize: 9),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
                // Badge untuk status redeem
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: reward.canRedeem ? Colors.green : Colors.grey[600],
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      reward.canRedeem 
                          ? (AppLocalizations.of(context)?.canRedeem ?? 'REDEEMABLE')
                          : (AppLocalizations.of(context)?.notEnoughPoints ?? 'NOT ENOUGH POINTS'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Area informasi - fixed height container (90px tersisa: 120 gambar + 90 info = 210)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8.0, 6.0, 8.0, 6.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Category/Restaurant name (HITAM, kapital, ukuran kecil, regular weight)
                    if (reward.categoryDisplay != null && reward.categoryDisplay!.isNotEmpty)
                      Text(
                        reward.categoryDisplay!.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 8,
                          fontWeight: FontWeight.normal,
                          letterSpacing: 0.2,
                          height: 1.0,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (reward.categoryDisplay != null && reward.categoryDisplay!.isNotEmpty)
                      const SizedBox(height: 3),
                    // Item name (hitam, kapital, ukuran sedang-besar, bold) - Fixed height
                    SizedBox(
                      height: 26, // Fixed height untuk 2 lines (13px per line dengan height 1.0)
                      child: Text(
                        reward.itemName.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.2,
                          height: 1.0,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 4), // Reduced spacing between item name and points
                    // Points (kuning, ukuran besar, bold) - Always visible at bottom
                    Text(
                      reward.pointsDisplay.toUpperCase(),
                      style: const TextStyle(
                        color: primaryYellow,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                        height: 1.0,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(IconData icon, String label, int index) {
    const Color primaryYellow = Color(0xFFFFD700);
    bool isSelected = _selectedIndex == index;
    bool isNotification = index == 4;
    
    return GestureDetector(
      onTap: () {
        if (index == 1) {
          // Navigate to BRAND
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const BrandsScreen(),
            ),
          );
        } else if (index == 2) {
          // Navigate to REWARD
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const RewardsScreen(),
            ),
          );
        } else if (index == 3) {
          // Navigate to WHAT'S ON
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WhatsOnScreen(),
            ),
          );
        } else if (index == 4) {
          // Navigate to NOTIFICATIONS
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const NotificationsScreen(),
            ),
          ).then((_) {
            // Refresh unread count when returning from notifications screen
            _loadUnreadNotificationCount();
          });
        } else {
          setState(() {
            _selectedIndex = index;
          });
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: isSelected ? const EdgeInsets.all(8.0) : EdgeInsets.zero,
                decoration: isSelected
                    ? BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(20),
                      )
                    : null,
                child: Icon(
                  icon,
                  color: isSelected ? primaryYellow : Colors.black,
                  size: 24,
                ),
              ),
              // Badge for unread notifications
              if (isNotification && _unreadNotificationCount > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Center(
                      child: Text(
                        _unreadNotificationCount > 99 ? '99+' : _unreadNotificationCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.black,
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (isSelected)
            Container(
              margin: const EdgeInsets.only(top: 4),
              width: 30,
              height: 2,
              color: primaryYellow,
            ),
        ],
      ),
    );
  }
  
  Widget _buildFloatingRewardButton() {
    const Color primaryYellow = Color(0xFFFFD700);
    bool isSelected = _selectedIndex == 2;
    
    return AnimatedBuilder(
      animation: _rewardBounceAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _rewardBounceAnimation.value),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RewardsScreen(),
                ),
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Floating black circle with logo
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/images/logobulathitam.png',
                      width: 40,
                      height: 40,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // REWARD label
                Text(
                  AppLocalizations.of(context)?.reward ?? 'REWARD',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                if (isSelected)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    width: 30,
                    height: 2,
                    color: primaryYellow,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showBannerDetail(banner_model.Banner banner) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      banner.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Banner Image
                    if (banner.image != null && banner.image!.isNotEmpty)
                      Container(
                        width: double.infinity,
                        height: 200,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.grey[200],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            banner.image!,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[200],
                                child: const Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey,
                                    size: 50,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    // Description
                    if (banner.description != null && banner.description!.isNotEmpty)
                      Text(
                        banner.description!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          height: 1.5,
                        ),
                      )
                    else
                      const Text(
                        'No description available',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
