import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../l10n/app_localizations.dart';
import 'home_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'brands_screen.dart';
import 'rewards_screen.dart';
import 'whats_on_screen.dart';
import 'faq_screen.dart';
import 'terms_conditions_screen.dart';
import 'about_us_screen.dart';
import 'benefits_screen.dart';
import 'update_profile_screen.dart';
import 'points_expiry_screen.dart';
import 'app_version_screen.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with TickerProviderStateMixin {
  int _selectedIndex = 2; // REWARD tab is selected
  late AnimationController _rewardAnimationController;
  late Animation<double> _rewardBounceAnimation;
  
  // Member data
  Map<String, dynamic>? _memberData;
  bool _isLoadingMember = true;
  final ImagePicker _imagePicker = ImagePicker();
  
  // Expiring points data
  Map<String, dynamic>? _expiringPointsData;
  bool _isLoadingExpiringPoints = true;

  @override
  void initState() {
    super.initState();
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
    
    // Load member profile and expiring points
    _loadMemberProfile();
    _loadExpiringPoints();
  }
  
  Future<void> _loadExpiringPoints() async {
    try {
      final token = await AuthService.getUserToken();
      if (token == null) {
        setState(() {
          _isLoadingExpiringPoints = false;
        });
        return;
      }

      final expiringData = await ApiService.getPointsExpiringSoon(authToken: token);
      setState(() {
        _expiringPointsData = expiringData;
        _isLoadingExpiringPoints = false;
      });
    } catch (e) {
      print('Error loading expiring points: $e');
      setState(() {
        _isLoadingExpiringPoints = false;
      });
    }
  }
  
  Future<void> _loadMemberProfile() async {
    try {
      final token = await AuthService.getUserToken();
      if (token == null) {
        setState(() {
          _isLoadingMember = false;
        });
        return;
      }

      final profile = await ApiService.getProfile(authToken: token);
      if (profile['success'] == true && profile['data'] != null) {
        setState(() {
          _memberData = profile['data'];
          _isLoadingMember = false;
        });
      } else {
        setState(() {
          _isLoadingMember = false;
        });
      }
    } catch (e) {
      print('Error loading member profile: $e');
      setState(() {
        _isLoadingMember = false;
      });
    }
  }
  
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image == null) return;

      final token = await AuthService.getUserToken();
      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login first'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      try {
        final response = await ApiService.uploadProfilePhoto(
          photoPath: image.path,
          authToken: token,
        );

        if (mounted) {
          Navigator.pop(context); // Close loading dialog

          if (response['success'] == true) {
            // Reload profile
            await _loadMemberProfile();
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Photo uploaded successfully'),
                backgroundColor: Colors.green,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(response['message'] ?? 'Failed to upload photo'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          Navigator.pop(context); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error uploading photo: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(AppLocalizations.of(context)?.takePhoto ?? 'Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(AppLocalizations.of(context)?.chooseFromGallery ?? 'Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel),
              title: Text(AppLocalizations.of(context)?.cancel ?? 'Cancel'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  // Format points with thousand separator
  String _formatCurrency(dynamic amount) {
    double value = 0;
    if (amount is int) {
      value = amount.toDouble();
    } else if (amount is double) {
      value = amount;
    } else if (amount is num) {
      value = amount.toDouble();
    } else if (amount is String) {
      value = double.tryParse(amount) ?? 0.0;
    }
    
    // Format currency (Indonesian format: 13.000.000)
    return value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  String _formatPoints(int points) {
    if (points >= 1000) {
      return points.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      );
    }
    return points.toString();
  }

  Widget _buildExpiringPointsText() {
    if (_isLoadingExpiringPoints) {
      return Text(
        AppLocalizations.of(context)?.loading ?? 'Loading...',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
      );
    }

    if (_expiringPointsData == null || 
        _expiringPointsData!['total_points'] == null || 
        _expiringPointsData!['total_points'] == 0) {
      return Text(
        AppLocalizations.of(context)?.noPointsExpiringSoon ?? 'No points expiring soon',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
      );
    }

    // Safe casting for total_points (handle int or double)
    final totalPointsValue = _expiringPointsData!['total_points'];
    final totalPoints = totalPointsValue is int
        ? totalPointsValue
        : (totalPointsValue is double
            ? totalPointsValue.toInt()
            : (totalPointsValue is num ? totalPointsValue.toInt() : 0));
    
    final expiresAtFormatted = _expiringPointsData!['expires_at_formatted'] as String?;
    
    // Safe casting for days_until_expiry (handle int or double)
    final daysUntilExpiryValue = _expiringPointsData!['days_until_expiry'];
    final daysUntilExpiry = daysUntilExpiryValue == null
        ? null
        : (daysUntilExpiryValue is int
            ? daysUntilExpiryValue
            : (daysUntilExpiryValue is double
                ? daysUntilExpiryValue.toInt()
                : (daysUntilExpiryValue is num ? daysUntilExpiryValue.toInt() : 0)));

    String expiryText;
    if (daysUntilExpiry != null && daysUntilExpiry >= 0) {
      if (daysUntilExpiry == 0) {
        expiryText = 'today';
      } else if (daysUntilExpiry == 1) {
        expiryText = 'tomorrow';
      } else {
        expiryText = '$daysUntilExpiry days';
      }
      expiryText = expiresAtFormatted != null 
          ? '$totalPoints JUST-Points will expire in $expiryText ($expiresAtFormatted)'
          : '$totalPoints JUST-Points will expire in $expiryText';
    } else {
      expiryText = expiresAtFormatted != null
          ? '$totalPoints JUST-Points will expire on $expiresAtFormatted'
          : '$totalPoints JUST-Points will expire soon';
    }

    return Text(
      expiryText,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.normal,
      ),
    );
  }

  // Get next level based on current level
  String _getNextLevel(String currentLevel) {
    switch (currentLevel.toUpperCase()) {
      case 'SILVER':
        return 'LOYAL';
      case 'LOYAL':
        return 'ELITE';
      case 'ELITE':
        return 'ELITE'; // Max level
      default:
        return 'LOYAL';
    }
  }

  // Get previous level based on current level
  String _getPreviousLevel(String currentLevel) {
    switch (currentLevel.toUpperCase()) {
      case 'LOYAL':
        return 'SILVER';
      case 'ELITE':
        return 'LOYAL';
      case 'SILVER':
      default:
        return 'SILVER'; // Min level
    }
  }

  // Get lower level to display on left (current or previous)
  String _getLowerLevel(String currentLevel) {
    final level = currentLevel.toUpperCase();
    // If Silver, show Silver (lowest). Otherwise show previous level
    if (level == 'SILVER') {
      return 'SILVER';
    }
    return _getPreviousLevel(currentLevel);
  }

  // Get higher level to display on right (next level)
  String _getHigherLevel(String currentLevel) {
    return _getNextLevel(currentLevel);
  }

  // Calculate progress percentage (0.0 to 1.0) based on rolling 12-month spending
  double _calculateProgress(String currentLevel, dynamic rolling12MonthSpending) {
    double spending = 0;
    if (rolling12MonthSpending is int) {
      spending = rolling12MonthSpending.toDouble();
    } else if (rolling12MonthSpending is double) {
      spending = rolling12MonthSpending;
    } else if (rolling12MonthSpending is num) {
      spending = rolling12MonthSpending.toDouble();
    } else if (rolling12MonthSpending is String) {
      spending = double.tryParse(rolling12MonthSpending) ?? 0;
    }

    // Define spending thresholds for each level
    // Based on: Silver (0-15M), Loyal (15M-40M), Elite (>40M)
    double silverToLoyal = 15000000; // 15 million (max for Silver, min for Loyal)
    double loyalToElite = 40000000; // 40 million (min for Elite)

    switch (currentLevel.toUpperCase()) {
      case 'SILVER':
        // Silver to Loyal: 0 to 15M
        return (spending / silverToLoyal).clamp(0.0, 1.0);
      case 'LOYAL':
        // Loyal to Elite: 15M to 40M (range: 25M)
        // Loyal members have spent 15M-40M, so we calculate progress from 15M to 40M
        double minForLoyal = 15000000; // Minimum for Loyal (Rp 15M)
        double maxForLoyal = 40000000; // Maximum for Loyal (Rp 40M)
        // If spending is less than 15M, they're still in Silver range (shouldn't happen if tier is Loyal)
        if (spending < minForLoyal) {
          return 0.0;
        }
        // Spending is 15M+, calculate progress to Elite (40M)
        return ((spending - minForLoyal) / (maxForLoyal - minForLoyal)).clamp(0.0, 1.0);
      case 'ELITE':
        // Elite is max level, no progress needed
        return 1.0; // Max level, 100% progress
      default:
        return 0.0;
    }
  }

  // Get progress text based on rolling 12-month spending
  String _getProgressText(String currentLevel, dynamic rolling12MonthSpending, [dynamic remainingToNextTier, String? nextTierFromApi]) {
    // If current tier is ELITE, no next tier
    if (currentLevel.toUpperCase() == 'ELITE') {
      return 'You have reached the highest level';
    }
    
    // Use remaining_to_next_tier from API if available (more accurate)
    if (remainingToNextTier != null) {
      double remaining = 0;
      if (remainingToNextTier is int) {
        remaining = remainingToNextTier.toDouble();
      } else if (remainingToNextTier is double) {
        remaining = remainingToNextTier;
      } else if (remainingToNextTier is num) {
        remaining = remainingToNextTier.toDouble();
      } else if (remainingToNextTier is String) {
        remaining = double.tryParse(remainingToNextTier) ?? 0;
      }
      
      // Use next_tier from API if available, otherwise calculate
      String nextLevel = (nextTierFromApi ?? _getNextLevel(currentLevel)).toUpperCase();
      
      if (remaining <= 0) {
        return 'You have reached $nextLevel status';
      }
      
      // Format currency (Indonesian format: 13.000.000)
      String formattedRemaining = remaining.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      );
      
      return 'IDR $formattedRemaining to $nextLevel status';
    }
    
    // Fallback to calculation if API data not available
    double spending = 0;
    if (rolling12MonthSpending is int) {
      spending = rolling12MonthSpending.toDouble();
    } else if (rolling12MonthSpending is double) {
      spending = rolling12MonthSpending;
    } else if (rolling12MonthSpending is num) {
      spending = rolling12MonthSpending.toDouble();
    } else if (rolling12MonthSpending is String) {
      spending = double.tryParse(rolling12MonthSpending) ?? 0;
    }

    String nextLevel = _getNextLevel(currentLevel);
    
    // Define spending thresholds
    // Based on: Silver (0-15M), Loyal (15M-40M), Elite (>40M)
    double silverToLoyal = 15000000; // 15 million (max for Silver, min for Loyal)
    double loyalToElite = 40000000; // 40 million (min for Elite)

    double remaining = 0;
    switch (currentLevel.toUpperCase()) {
      case 'SILVER':
        // Need to reach 15M to become Loyal
        remaining = (silverToLoyal - spending).clamp(0, double.infinity);
        break;
      case 'LOYAL':
        // Loyal members: 15M-40M, need to reach 40M to become Elite
        double minForLoyal = 15000000; // Minimum for Loyal (Rp 15M)
        double maxForLoyal = 40000000; // Maximum for Loyal (Rp 40M)
        if (spending < minForLoyal) {
          // Shouldn't happen if tier is Loyal, but handle it
          remaining = (minForLoyal - spending).clamp(0, double.infinity);
        } else {
          // Calculate remaining to Elite (40M)
          remaining = (maxForLoyal - spending).clamp(0, double.infinity);
        }
        break;
      case 'ELITE':
        // Elite is max level, no next tier
        return 'You have reached the highest level';
      default:
        remaining = silverToLoyal;
    }

    if (remaining <= 0) {
      return 'You have reached $nextLevel status';
    }

    // Format currency (Indonesian format: 13.000.000)
    String formattedRemaining = remaining.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );

    return 'IDR $formattedRemaining to $nextLevel status';
  }

  @override
  void dispose() {
    _rewardAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryYellow = Color(0xFFDBAB27); // Fine Gold

    return Scaffold(
      backgroundColor: Colors.transparent,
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
          Column(
            children: [
              // Header Section (Gold Background)
              Container(
                color: primaryYellow,
                child: Stack(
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
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                        child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Top Row: Avatar + Name/ID
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // User Avatar (Clickable) - Larger with camera icon
                            GestureDetector(
                              onTap: _showImageSourceDialog,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: primaryYellow,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.black, width: 2.5),
                                    ),
                                    child: _isLoadingMember
                                        ? const Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                                            ),
                                          )
                                        : _memberData?['photo'] != null
                                            ? ClipOval(
                                                child: Image.network(
                                                  _memberData!['photo'],
                                                  width: 80,
                                                  height: 80,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) {
                                                    return const Icon(
                                                      Icons.person,
                                                      color: Colors.black,
                                                      size: 50,
                                                    );
                                                  },
                                                ),
                                              )
                                            : const Icon(
                                                Icons.person,
                                                color: Colors.black,
                                                size: 50,
                                              ),
                                  ),
                                  // Camera icon badge (bottom right)
                                  Positioned(
                                    right: -2,
                                    bottom: -2,
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: Colors.black,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: const Color(0xFFDBAB27), width: 2),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt,
                                        color: Color(0xFFDBAB27), // primaryYellow
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            // User Name and ID
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _isLoadingMember
                                        ? 'Loading...'
                                        : (_memberData?['nama_lengkap'] ?? 'Member'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      letterSpacing: 0.5,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _isLoadingMember
                                        ? '...'
                                        : (_memberData?['member_id'] ?? ''),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      letterSpacing: 0.3,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _isLoadingMember
                                        ? '...'
                                        : '${AppLocalizations.of(context)?.totalSpending1Year ?? 'Total Spending (1 Year)'}: Rp ${_formatCurrency(() {
                                            dynamic spending = _memberData?['rolling_12_month_spending'] ?? _memberData?['tier_progress']?['rolling_12_month_spending'] ?? 0;
                                            if (spending is int) {
                                              return spending.toDouble();
                                            } else if (spending is double) {
                                              return spending;
                                            } else if (spending is num) {
                                              return spending.toDouble();
                                            } else if (spending is String) {
                                              return double.tryParse(spending) ?? 0.0;
                                            }
                                            return 0.0;
                                          }())}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      letterSpacing: 0.2,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Loyalty Progress Section - Enhanced Design
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: primaryYellow.withOpacity(0.4),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Tier Labels Row
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Current Tier (Left)
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                  Text(
                                    AppLocalizations.of(context)?.currentTier ?? 'CURRENT',
                                    style: TextStyle(
                                      color: Colors.grey[300],
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    (_memberData?['member_level'] ?? 'Silver').toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                    ],
                                  ),
                                  // Next Tier (Right)
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        AppLocalizations.of(context)?.nextTier ?? 'NEXT TIER',
                                        style: TextStyle(
                                          color: Colors.grey[300],
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        (_memberData?['tier_progress']?['next_tier'] ?? _getHigherLevel(_memberData?['member_level'] ?? 'Silver')).toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Progress Bar with Percentage
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Percentage and Progress Bar Row
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      // Percentage Text
                                      Text(
                                        '${((() {
                                          dynamic progressValue = _memberData?['tier_progress']?['progress'];
                                          if (progressValue != null) {
                                            if (progressValue is int) {
                                              return progressValue.toDouble();
                                            } else if (progressValue is double) {
                                              return progressValue;
                                            } else if (progressValue is num) {
                                              return progressValue.toDouble();
                                            }
                                          }
                                          return _calculateProgress(
                                            _memberData?['member_level'] ?? 'Silver', 
                                            _memberData?['rolling_12_month_spending'] ?? _memberData?['tier_progress']?['rolling_12_month_spending'] ?? 0
                                          );
                                        })() * 100).toStringAsFixed(1)}%',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      // Progress Text
                                      Expanded(
                                        child: Text(
                                          _getProgressText(
                                            _memberData?['member_level'] ?? 'Silver', 
                                            () {
                                              dynamic spending = _memberData?['tier_progress']?['rolling_12_month_spending'] ?? _memberData?['rolling_12_month_spending'] ?? 0;
                                              if (spending is int) {
                                                return spending.toDouble();
                                              } else if (spending is double) {
                                                return spending;
                                              } else if (spending is num) {
                                                return spending.toDouble();
                                              } else if (spending is String) {
                                                return double.tryParse(spending) ?? 0.0;
                                              }
                                              return 0.0;
                                            }(),
                                            _memberData?['tier_progress']?['remaining_to_next_tier'],
                                            _memberData?['tier_progress']?['next_tier']
                                          ),
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            color: Colors.grey[300],
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  // Enhanced Progress Bar
                                  Container(
                                    height: 14,
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.4),
                                      borderRadius: BorderRadius.circular(7),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Stack(
                                      children: [
                                        // Background
                                        Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(7),
                                          ),
                                        ),
                                        // Progress Fill
                                        FractionallySizedBox(
                                          alignment: Alignment.centerLeft,
                                          widthFactor: (() {
                                            dynamic progressValue = _memberData?['tier_progress']?['progress'];
                                            if (progressValue != null) {
                                              if (progressValue is int) {
                                                return progressValue.toDouble().clamp(0.01, 1.0);
                                              } else if (progressValue is double) {
                                                return progressValue.clamp(0.01, 1.0);
                                              } else if (progressValue is num) {
                                                return progressValue.toDouble().clamp(0.01, 1.0);
                                              }
                                            }
                                            return _calculateProgress(
                                              _memberData?['member_level'] ?? 'Silver', 
                                              () {
                                                dynamic spending = _memberData?['rolling_12_month_spending'] ?? _memberData?['tier_progress']?['rolling_12_month_spending'] ?? 0;
                                                if (spending is int) {
                                                  return spending.toDouble();
                                                } else if (spending is double) {
                                                  return spending;
                                                } else if (spending is num) {
                                                  return spending.toDouble();
                                                } else if (spending is String) {
                                                  return double.tryParse(spending) ?? 0.0;
                                                }
                                                return 0.0;
                                              }()
                                            ).clamp(0.01, 1.0);
                                          }()),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  primaryYellow,
                                                  primaryYellow.withOpacity(0.8),
                                                ],
                                                begin: Alignment.centerLeft,
                                                end: Alignment.centerRight,
                                              ),
                                              borderRadius: BorderRadius.circular(7),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: primaryYellow.withOpacity(0.4),
                                                  blurRadius: 6,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                    ),
                  ],
                ),
              ),
              // Black Points Section
              Container(
                width: double.infinity,
                color: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Total Points with Label
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          _isLoadingMember
                              ? '...'
                              : _formatPoints(_memberData?['just_points'] ?? 0),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 52,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'JUST-Points',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildExpiringPointsText(),
                    const SizedBox(height: 20),
                    // Expiry Link
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PointsExpiryScreen(),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)?.pointsExpiringSoon ?? 'JUST-POINTS EXPIRY',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white,
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Menu List
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _buildMenuItem(AppLocalizations.of(context)?.updateProfile ?? 'UPDATE PROFILE', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const UpdateProfileScreen(),
                        ),
                      ).then((_) {
                        // Reload profile after update
                        _loadMemberProfile();
                      });
                    }),
                    _buildMenuItem(AppLocalizations.of(context)?.history ?? 'HISTORY', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HistoryScreen(),
                        ),
                      );
                    }),
                    _buildMenuItem(AppLocalizations.of(context)?.settings ?? 'SETTINGS', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      );
                    }),
                    _buildMenuItem(AppLocalizations.of(context)?.benefits ?? 'BENEFITS', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BenefitsScreen(),
                        ),
                      );
                    }),
                    _buildMenuItem(AppLocalizations.of(context)?.faq ?? 'FAQ', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FaqScreen(),
                        ),
                      );
                    }),
                    _buildMenuItem(AppLocalizations.of(context)?.termConditions ?? 'TERMS & CONDITIONS', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TermsConditionsScreen(),
                        ),
                      );
                    }),
                    _buildMenuItem(AppLocalizations.of(context)?.aboutUs ?? 'ABOUT US', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AboutUsScreen(),
                        ),
                      );
                    }),
                    _buildMenuItem(AppLocalizations.of(context)?.appVersion ?? 'INFO VERSI APLIKASI', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AppVersionScreen(),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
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
                _buildNavItem(Icons.home, AppLocalizations.of(context)?.home ?? 'HOME', 0),
                _buildNavItem(Icons.store, AppLocalizations.of(context)?.brand ?? 'BRAND', 1),
                const SizedBox(width: 60), // Space for floating REWARD button
                _buildNavItem(Icons.calendar_today, AppLocalizations.of(context)?.whatsOn ?? "WHAT'S ON", 3),
                _buildNavItem(Icons.notifications, AppLocalizations.of(context)?.notif ?? 'NOTIF', 4),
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

  Widget _buildMenuItem(String title, VoidCallback onTap) {
    return Column(
      children: [
        Container(
          color: Colors.white,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            title: Text(
              title,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              color: Colors.black,
              size: 14,
            ),
            onTap: onTap,
          ),
        ),
        // Dotted line separator
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: CustomPaint(
            painter: DottedLinePainter(),
            size: const Size(double.infinity, 1),
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    const Color primaryYellow = Color(0xFFDBAB27);
    bool isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () {
        if (index == 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else if (index == 1) {
          // Navigate to BRAND
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const BrandsScreen(),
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
        } else {
          setState(() {
            _selectedIndex = index;
          });
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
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
    const Color primaryYellow = Color(0xFFDBAB27);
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
}

// Custom Painter untuk dotted line
class DottedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.grey[400]!
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const double dashWidth = 5;
    const double dashSpace = 3;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + dashWidth, 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

