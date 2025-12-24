import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/reward.dart' as reward_model;
import '../l10n/app_localizations.dart';
import 'reward_detail_screen.dart';
import 'home_screen.dart';
import 'brands_screen.dart';
import 'rewards_screen.dart';
import 'whats_on_screen.dart';

class RewardBrandDetailScreen extends StatefulWidget {
  final int brandId;
  final String brandName;

  const RewardBrandDetailScreen({
    super.key,
    required this.brandId,
    required this.brandName,
  });

  @override
  State<RewardBrandDetailScreen> createState() => _RewardBrandDetailScreenState();
}

class _RewardBrandDetailScreenState extends State<RewardBrandDetailScreen> {
  List<Map<String, dynamic>> _outlets = [];
  bool _isLoading = true;
  Map<String, dynamic>? _brandInfo;

  @override
  void initState() {
    super.initState();
    _loadOutletsWithRewards();
  }

  Future<void> _loadOutletsWithRewards() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final token = await AuthService.getUserToken();
      final data = await ApiService.getBrandOutletsWithRewards(
        authToken: token,
        brandId: widget.brandId,
      );

      if (data != null) {
        setState(() {
          _brandInfo = data['brand'];
          _outlets = List<Map<String, dynamic>>.from(data['outlets'] ?? []);
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading outlets with rewards: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryYellow = Color(0xFFDBAB27);

    return Scaffold(
      backgroundColor: Colors.transparent, // Changed to transparent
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
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  widget.brandName,
                  style: const TextStyle(
                    color: Colors.white, // Changed to white
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                centerTitle: true,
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
          _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFDBAB27)),
                  ),
                )
              : _outlets.isEmpty
                  ? Center(
                      child: Text(
                        AppLocalizations.of(context)?.noRewardsAvailable ?? 'No rewards available',
                        style: const TextStyle(
                          color: Colors.white, // Changed to white
                          fontSize: 16,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80), // Added bottom padding for footer
                      itemCount: _outlets.length,
                      itemBuilder: (context, index) {
                        final outlet = _outlets[index];
                        return _buildOutletSection(outlet);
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

  Widget _buildOutletSection(Map<String, dynamic> outlet) {
    const Color primaryYellow = Color(0xFFDBAB27);
    final List<dynamic> rewards = outlet['rewards'] ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Outlet Name
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              outlet['name'] ?? 'Outlet',
              style: const TextStyle(
                color: Colors.white, // Changed to white
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
          // Rewards Slider
          if (rewards.isNotEmpty)
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: rewards.length,
                itemBuilder: (context, index) {
                  final rewardData = rewards[index];
                  return _buildRewardCard(rewardData);
                },
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3), // Changed to dark semi-transparent
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: primaryYellow.withOpacity(0.3), width: 1),
              ),
              child: Text(
                'No rewards available at this outlet',
                style: TextStyle(
                  color: Colors.grey[300], // Changed to light grey
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRewardCard(Map<String, dynamic> rewardData) {
    const Color primaryYellow = Color(0xFFDBAB27);
    final canRedeem = rewardData['can_redeem'] ?? false;

    return GestureDetector(
      onTap: () {
        // Convert to Reward model
        try {
          // Map API response to Reward model format
          final rewardJson = {
            'id': rewardData['id'],
            'item_id': rewardData['id'], // Use id as item_id if not provided
            'item_name': rewardData['name'],
            'points_required': rewardData['point_required'] ?? 0,
            'image': rewardData['image'],
            'description': rewardData['description'],
            'serial_code': rewardData['serial_code'],
            'can_redeem': canRedeem,
            'is_challenge_reward': false,
            'all_outlets': true,
            'outlets': [],
          };
          
          final reward = reward_model.Reward.fromJson(rewardJson);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RewardDetailScreen(reward: reward),
            ),
          );
        } catch (e) {
          print('Error converting reward data: $e');
          print('Reward data: $rewardData');
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8), // Clip to prevent overflow
        child: Container(
          width: 160,
          height: 220, // Increased height slightly to prevent overflow
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: Colors.white, // Keep white for card background (contrast with dark background)
            borderRadius: BorderRadius.circular(8), // Added border radius
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            // Reward Image with Badge - Fixed height
            Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: 120, // Fixed height untuk gambar
                  child: rewardData['image'] != null
                      ? CachedNetworkImage(
                          imageUrl: rewardData['image'],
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
                      color: canRedeem ? Colors.green : Colors.grey[600],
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
                      canRedeem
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
            // Reward Info - Fixed height container
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8.0, 4.0, 8.0, 4.0), // Reduced padding
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Distribute space evenly
                  children: [
                    // Top section: Category and Item name
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Category/Restaurant name (jika ada) - HITAM, kapital, ukuran kecil, regular weight
                        if (rewardData['category_name'] != null && rewardData['category_name'].toString().isNotEmpty)
                          Text(
                            rewardData['category_name'].toString().toUpperCase(),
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
                        if (rewardData['category_name'] != null && rewardData['category_name'].toString().isNotEmpty)
                          const SizedBox(height: 2), // Reduced spacing
                        // Item name (hitam, kapital, ukuran sedang-besar, bold) - Fixed height
                        SizedBox(
                          height: 22, // Further reduced height
                          child: Text(
                            (rewardData['name'] ?? 'Reward').toString().toUpperCase(),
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
                      ],
                    ),
                    // Points (kuning, ukuran besar, bold) - Always visible at bottom
                    Text(
                      '${rewardData['point_required'] ?? 0} JUST-POINT',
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

  Widget _buildNavItem(IconData icon, String label, int index) {
    const Color primaryYellow = Color(0xFFDBAB27);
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
    const Color primaryYellow = Color(0xFFDBAB27);
    bool isSelected = false;

    return GestureDetector(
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
    );
  }
}

