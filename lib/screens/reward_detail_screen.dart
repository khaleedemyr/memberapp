import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/reward.dart' as reward_model;
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../l10n/app_localizations.dart';
import 'home_screen.dart';
import 'brands_screen.dart';
import 'rewards_screen.dart';
import 'whats_on_screen.dart';
import 'notifications_screen.dart';

class RewardDetailScreen extends StatefulWidget {
  final reward_model.Reward reward;

  const RewardDetailScreen({
    super.key,
    required this.reward,
  });

  @override
  State<RewardDetailScreen> createState() => _RewardDetailScreenState();
}

class _RewardDetailScreenState extends State<RewardDetailScreen> with TickerProviderStateMixin {
  int _selectedIndex = 2; // REWARD tab is selected
  int _unreadNotificationCount = 0;
  late AnimationController _rewardAnimationController;
  late Animation<double> _rewardBounceAnimation;
  
  // Member data
  Map<String, dynamic>? _memberData;
  bool _isLoadingMember = true;
  int _memberPoints = 0;
  
  // Reward data (refreshed from API)
  reward_model.Reward? _refreshedReward;
  bool _isLoadingReward = false;

  @override
  void initState() {
    super.initState();
    _loadUnreadNotificationCount();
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
    
    // Load member profile to get points
    _loadMemberProfile();
    // Refresh reward data from API to get latest serial_code
    _refreshRewardData();
  }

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
  
  Future<void> _refreshRewardData() async {
    try {
      setState(() {
        _isLoadingReward = true;
      });
      
      final token = await AuthService.getUserToken();
      if (token == null) {
        setState(() {
          _isLoadingReward = false;
        });
        return;
      }

      // Load all rewards from API
      final rewards = await ApiService.getRewards(authToken: token);
      
      // Find the reward with matching ID
      try {
        final rewardData = rewards.firstWhere(
          (r) => r['id'] == widget.reward.id,
        );
        
        // Debug: Print reward data from API
        print('Reward Detail - API reward data for ID ${widget.reward.id}:');
        print('  all_outlets: ${rewardData['all_outlets']}');
        print('  outlets: ${rewardData['outlets']}');
        print('  outlets count: ${rewardData['outlets'] != null ? (rewardData['outlets'] as List).length : 0}');
        
        setState(() {
          _refreshedReward = reward_model.Reward.fromJson(rewardData);
          _isLoadingReward = false;
        });
        
        // Debug: Print parsed reward
        print('Reward Detail - Parsed reward:');
        print('  allOutlets: ${_refreshedReward?.allOutlets}');
        print('  outlets count: ${_refreshedReward?.outlets.length}');
        print('  outlets: ${_refreshedReward?.outlets}');
      } catch (e) {
        // Reward not found in API response, use original reward
        setState(() {
          _isLoadingReward = false;
        });
      }
    } catch (e) {
      print('Error refreshing reward data: $e');
      setState(() {
        _isLoadingReward = false;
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
          _memberPoints = profile['data']?['just_points'] ?? 0;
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
  
  bool get _hasEnoughPoints {
    return _memberPoints >= widget.reward.pointsRequired;
  }
  
  // Get the reward to display (use refreshed data if available, otherwise use widget.reward)
  reward_model.Reward get _displayReward {
    return _refreshedReward ?? widget.reward;
  }
  
  // Check if should show QR code and serial number
  bool get _shouldShowQRCode {
    final reward = _displayReward;
    // Hide QR code and serial code if:
    // 1. Challenge reward is expired
    // 2. Challenge reward is already redeemed
    if (reward.isChallengeReward) {
      if (reward.isExpired || reward.rewardRedeemedAt != null) {
        return false;
      }
    }
    // Show if: can redeem AND has serial code (for regular rewards)
    // OR: is challenge reward AND has serial code (already claimed but not redeemed/expired)
    return (reward.canRedeem && reward.serialCode != null && reward.serialCode!.isNotEmpty) ||
           (reward.isChallengeReward && reward.serialCode != null && reward.serialCode!.isNotEmpty);
  }

  String _formatPoints(int points) {
    return points.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      // Format: "DD MMMM YYYY, HH:mm"
      final months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 
                     'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
      final day = dateTime.day.toString().padLeft(2, '0');
      final month = months[dateTime.month - 1];
      final year = dateTime.year;
      final hour = dateTime.hour.toString().padLeft(2, '0');
      final minute = dateTime.minute.toString().padLeft(2, '0');
      return '$day $month $year, $hour:$minute';
    } catch (e) {
      return dateTimeString; // Return original string if parsing fails
    }
  }

  @override
  void dispose() {
    _rewardAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryYellow = Color(0xFFDBAB27);

    return Scaffold(
      backgroundColor: Colors.white,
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
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                              onPressed: () {
                                Navigator.pop(context);
                              },
                            ),
                            const Expanded(
                              child: Text(
                                'REWARD DETAIL',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 48), // Balance space for back button
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Reward Image
                      if (widget.reward.image != null && widget.reward.image!.isNotEmpty)
                        Container(
                          width: double.infinity,
                          height: 250,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              imageUrl: widget.reward.image!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 250,
                              placeholder: (context, url) => Container(
                                width: double.infinity,
                                height: 250,
                                color: Colors.grey[200],
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                width: double.infinity,
                                height: 250,
                                color: Colors.grey[200],
                                child: const Center(
                                  child: Icon(Icons.restaurant_menu, size: 50, color: Colors.grey),
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        Container(
                          width: double.infinity,
                          height: 250,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(
                            child: Icon(Icons.restaurant_menu, size: 50, color: Colors.grey),
                          ),
                        ),
                      const SizedBox(height: 24),
                      // Reward Info
                      Text(
                        widget.reward.itemName.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (widget.reward.categoryDisplay != null && widget.reward.categoryDisplay!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          widget.reward.categoryDisplay!,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      // Description
                      if (widget.reward.description != null && widget.reward.description!.isNotEmpty) ...[
                        Text(
                          widget.reward.description!,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      // Points Required
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: primaryYellow.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.stars, color: primaryYellow, size: 24),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.reward.pointsDisplay.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  if (!_isLoadingMember) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Your Points: ${_formatPoints(_memberPoints)} JUST-POINT',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: _hasEnoughPoints ? Colors.green : Colors.red,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Show message if not enough points
                      if (!_isLoadingMember && !_hasEnoughPoints) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline, color: Colors.red, size: 24),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'You need ${_formatPoints(widget.reward.pointsRequired - _memberPoints)} more points to redeem this reward',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.red,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      // Outlet Information
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.store, color: Colors.blue, size: 24),
                                const SizedBox(width: 12),
                                Text(
                                  AppLocalizations.of(context)?.availableAt ?? 'Available at',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Display outlet information
                            Builder(
                              builder: (context) {
                                // If outlets list is not empty, show specific outlets
                                if (_displayReward.outlets.isNotEmpty) {
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: _displayReward.outlets.map((outlet) {
                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 8.0),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.location_on, color: Colors.blue, size: 18),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                outlet['name'] as String? ?? 'Unknown Outlet',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  );
                                } else {
                                  // No specific outlets = all outlets
                                  return Text(
                                    AppLocalizations.of(context)?.allOutlets ?? 'All Outlets',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      // QR Code and Serial Number - show if can redeem and has serial code
                      if (_shouldShowQRCode) ...[
                        const SizedBox(height: 32),
                        // QR Code Section
                        Center(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20.0),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: QrImageView(
                                  data: _displayReward.serialCode!,
                                  version: QrVersions.auto,
                                  size: 250.0,
                                  backgroundColor: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 24),
                              // Serial Number Text
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: Column(
                                  children: [
                                    const Text(
                                      'SERIAL NUMBER',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black54,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _displayReward.serialCode!,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      // Show redeemed/expired information for challenge rewards
                      if (_displayReward.isChallengeReward && (!_shouldShowQRCode)) ...[
                        const SizedBox(height: 32),
                        // Expired Information (show first if expired)
                        if (_displayReward.isExpired && _displayReward.rewardRedeemedAt == null) ...[
                          Container(
                            padding: const EdgeInsets.all(16.0),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red.withOpacity(0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.cancel, color: Colors.red, size: 24),
                                    const SizedBox(width: 12),
                                    const Text(
                                      'REWARD TELAH EXPIRED',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                                if (_displayReward.rewardExpiresAt != null) ...[
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      const Icon(Icons.access_time, color: Colors.red, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Tanggal Expire',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.red,
                                                fontWeight: FontWeight.normal,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              _formatDateTime(_displayReward.rewardExpiresAt!),
                                              style: const TextStyle(
                                                fontSize: 14,
                                                color: Colors.red,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ]
                        // Redeemed Information (only if not expired)
                        else if (_displayReward.rewardRedeemedAt != null) ...[
                          Container(
                            padding: const EdgeInsets.all(16.0),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.orange.withOpacity(0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.check_circle, color: Colors.orange, size: 24),
                                    const SizedBox(width: 12),
                                    const Text(
                                      'SUDAH DI REDEEM',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.orange,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                if (_displayReward.rewardRedeemedAt != null) ...[
                                  Row(
                                    children: [
                                      const Icon(Icons.access_time, color: Colors.white, size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Tanggal Redeem: ${_formatDateTime(_displayReward.rewardRedeemedAt!)}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                if (_displayReward.redeemedOutletName != null) ...[
                                  Row(
                                    children: [
                                      const Icon(Icons.store, color: Colors.white, size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Outlet: ${_displayReward.redeemedOutletName}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        // Expired Information
                        if (_displayReward.isExpired && _displayReward.rewardRedeemedAt == null) ...[
                          Container(
                            padding: const EdgeInsets.all(16.0),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red.withOpacity(0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.error_outline, color: Colors.red, size: 24),
                                    const SizedBox(width: 12),
                                    const Text(
                                      'EXPIRED',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                if (_displayReward.rewardExpiresAt != null) ...[
                                  Row(
                                    children: [
                                      const Icon(Icons.access_time, color: Colors.white, size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Kedaluwarsa: ${_formatDateTime(_displayReward.rewardExpiresAt!)}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                      const SizedBox(height: 80), // Space for footer
                    ],
                  ),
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
            // Background SVG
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
                _buildBottomNavItem(Icons.home, 'HOME', 0),
                _buildBottomNavItem(Icons.store, 'BRAND', 1),
                const SizedBox(width: 60), // Space for floating REWARD button
                _buildBottomNavItem(Icons.calendar_today, 'WHAT\'S ON', 3),
                _buildBottomNavItem(Icons.notifications, 'NOTIF', 4),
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

  Widget _buildBottomNavItem(IconData icon, String label, int index) {
    const Color primaryYellow = Color(0xFFDBAB27);
    bool isSelected = _selectedIndex == index;
    bool isNotification = index == 4;
    
    return GestureDetector(
      onTap: () {
        if (index == 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const HomeScreen(),
            ),
          );
        } else if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const BrandsScreen(),
            ),
          );
        } else if (index == 2) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const RewardsScreen(),
            ),
          );
        } else if (index == 3) {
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
                const SizedBox(height: 4),
                Text(
                  'REWARD',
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

