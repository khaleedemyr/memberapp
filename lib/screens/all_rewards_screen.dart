import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/reward.dart' as reward_model;
import '../l10n/app_localizations.dart';
import 'home_screen.dart';
import 'reward_detail_screen.dart';
import 'brands_screen.dart';
import 'rewards_screen.dart';
import 'whats_on_screen.dart';

class AllRewardsScreen extends StatefulWidget {
  const AllRewardsScreen({super.key});

  @override
  State<AllRewardsScreen> createState() => _AllRewardsScreenState();
}

class _AllRewardsScreenState extends State<AllRewardsScreen> {
  List<reward_model.Reward> _rewards = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRewards();
  }

  Future<void> _loadRewards() async {
    try {
      // Get auth token for authenticated request
      final token = await AuthService.getUserToken();
      // Use screen=home to get all rewards from member_apps_rewards table only (no challenge rewards)
      final rewardsData = await ApiService.getRewards(authToken: token, screen: 'home');
      setState(() {
        // Handle both List and Map return types
        if (rewardsData is List) {
          _rewards = rewardsData.map((json) => reward_model.Reward.fromJson(json)).toList();
        } else if (rewardsData is Map) {
          // If API returns grouped structure, combine all
          final allRewards = <Map<String, dynamic>>[];
          if (rewardsData['challenge_rewards'] != null) {
            allRewards.addAll(List<Map<String, dynamic>>.from(rewardsData['challenge_rewards']));
          }
          if (rewardsData['redeemable_rewards'] != null) {
            allRewards.addAll(List<Map<String, dynamic>>.from(rewardsData['redeemable_rewards']));
          }
          _rewards = allRewards.map((json) => reward_model.Reward.fromJson(json)).toList();
        } else {
          _rewards = [];
        }
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading rewards: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryYellow = Color(0xFFFFD700); // Same as home screen

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: const BoxDecoration(
            color: primaryYellow,
          ),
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
              AppBar(
                backgroundColor: Colors.transparent,
                title: Text(
                  AppLocalizations.of(context)?.allRewards ?? 'ALL REWARDS',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const HomeScreen()),
                    );
                  },
                ),
                elevation: 0,
              ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          // Background Image (same as home screen)
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.jpg',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          // Content
          _isLoading
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : _rewards.isEmpty
                  ? Center(
                      child: Text(
                        AppLocalizations.of(context)?.noRewardsAvailable ?? 'No rewards available',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16.0),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: _rewards.length,
                      itemBuilder: (context, index) {
                        final reward = _rewards[index];
                        return _buildRewardCard(reward);
                      },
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

  Widget _buildNavItem(IconData icon, String label, int index) {
    const Color primaryYellow = Color(0xFFFFD700);
    bool isSelected = false; // This screen doesn't have selected index

    return GestureDetector(
      onTap: () {
        if (index == 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const BrandsScreen()),
          );
        } else if (index == 3) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => WhatsOnScreen()),
          );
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
    const Color primaryYellow = Color(0xFFFFD700);
    bool isSelected = false;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const RewardsScreen()),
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
    );
  }

  Widget _buildRewardCard(reward_model.Reward reward) {
    const Color primaryYellow = Color(0xFFFFD700); // Same as home screen
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RewardDetailScreen(reward: reward),
          ),
        );
      },
      child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: [
          // Image area - fixed height
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 140, // Fixed height untuk gambar
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                  child: reward.image != null && reward.image!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: reward.image!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 140,
                          placeholder: (context, url) => Container(
                            width: double.infinity,
                            height: 140,
                            color: Colors.grey[200],
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            width: double.infinity,
                            height: 140,
                            color: Colors.grey[200],
                            child: const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.restaurant_menu, color: Colors.grey, size: 40),
                                  SizedBox(height: 8),
                                  Text(
                                    'Food Image',
                                    style: TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : Container(
                          width: double.infinity,
                          height: 140,
                          color: Colors.grey[200],
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.restaurant_menu, color: Colors.grey, size: 40),
                                SizedBox(height: 8),
                                Text(
                                  'Food Image',
                                  style: TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ),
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
          // Info area - fixed height container
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10.0, 8.0, 10.0, 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Category
                  if (reward.categoryDisplay != null && reward.categoryDisplay!.isNotEmpty)
                    Text(
                      reward.categoryDisplay!.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 9,
                        fontWeight: FontWeight.normal,
                        letterSpacing: 0.2,
                        height: 1.0,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (reward.categoryDisplay != null && reward.categoryDisplay!.isNotEmpty)
                    const SizedBox(height: 4),
                  // Item name - Fixed height
                  SizedBox(
                    height: 32, // Fixed height untuk 2 lines
                    child: Text(
                      reward.itemName.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                        height: 1.0,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    ),
                  const SizedBox(height: 4), // Reduced spacing between item name and points
                  // Points - Always visible at bottom
                  Text(
                    reward.pointsDisplay.toUpperCase(),
                    style: const TextStyle(
                      color: primaryYellow,
                      fontSize: 11,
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
    );
  }
}

