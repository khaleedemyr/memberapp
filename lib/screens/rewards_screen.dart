import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../models/reward.dart' as reward_model;
import '../l10n/app_localizations.dart';
import 'categories_screen.dart';
import 'brands_screen.dart';
import 'my_vouchers_screen.dart';
import 'voucher_store_screen.dart';
import 'all_rewards_screen.dart';
import 'reward_brand_screen.dart';
import 'home_screen.dart';
import 'whats_on_screen.dart';
import 'notifications_screen.dart';
import 'reward_detail_screen.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  int _selectedTab = 0; // 0 = BROWSE, 1 = MY VOUCHERS, 2 = VOUCHER STORE
  int _selectedIndex = 2; // REWARD tab is selected
  int _unreadNotificationCount = 0;

  // Reward data from API - grouped for reward screen
  List<reward_model.Reward> _challengeRewards = []; // Rewards from challenges
  List<reward_model.Reward> _redeemableRewards = []; // Regular rewards that can be redeemed
  bool _isLoadingRewards = true;
  bool _isLoadingMoreChallengeRewards = false;
  int _challengeRewardsOffset = 0;
  static const int _challengeRewardsLimit = 4;
  bool _hasMoreChallengeRewards = true;
  
  // For redeemable rewards pagination
  bool _isLoadingMoreRedeemableRewards = false;
  int _redeemableRewardsOffset = 0;
  static const int _redeemableRewardsLimit = 4;
  bool _hasMoreRedeemableRewards = true;
  
  // Member data
  Map<String, dynamic>? _memberData;
  bool _isLoadingMember = true;

  @override
  void initState() {
    super.initState();
    _loadRewards();
    _loadMemberProfile();
    _loadUnreadNotificationCount();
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
  void dispose() {
    super.dispose();
  }

  // Load rewards from API
  Future<void> _loadRewards({bool loadMoreChallengeRewards = false, bool loadMoreRedeemableRewards = false}) async {
    try {
      // Get auth token for authenticated request
      final token = await AuthService.getUserToken();
      
      // Calculate offset before API call
      // For load more, use current list length as offset
      final currentChallengeOffset = loadMoreChallengeRewards ? _challengeRewards.length : 0;
      final currentRedeemableOffset = loadMoreRedeemableRewards ? _redeemableRewards.length : 0;
      
      print('API Call - Challenge offset: $currentChallengeOffset, Redeemable offset: $currentRedeemableOffset');
      
      if (loadMoreChallengeRewards) {
        setState(() {
          _isLoadingMoreChallengeRewards = true;
        });
      } else if (loadMoreRedeemableRewards) {
        setState(() {
          _isLoadingMoreRedeemableRewards = true;
        });
      } else {
        setState(() {
          _isLoadingRewards = true;
          _challengeRewardsOffset = 0;
          _challengeRewards = [];
          _redeemableRewardsOffset = 0;
          _redeemableRewards = [];
        });
      }
      
      // Use screen=reward parameter to get grouped rewards with pagination
      final rewardsData = await ApiService.getRewards(
        authToken: token, 
        screen: 'reward',
        challengeLimit: _challengeRewardsLimit,
        challengeOffset: currentChallengeOffset,
        redeemableLimit: _redeemableRewardsLimit,
        redeemableOffset: currentRedeemableOffset,
      );
      
      setState(() {
        // Handle grouped structure from API
        if (rewardsData is Map) {
          final challengeRewardsList = rewardsData['challenge_rewards'] ?? [];
          final redeemableRewardsList = rewardsData['redeemable_rewards'] ?? [];
          
          final newChallengeRewards = (challengeRewardsList as List)
              .map((json) => reward_model.Reward.fromJson(json))
              .toList();
          
          print('Challenge Rewards - Load More: $loadMoreChallengeRewards');
          print('Challenge Rewards - Current list length: ${_challengeRewards.length}');
          print('Challenge Rewards - New items: ${newChallengeRewards.length}');
          print('Challenge Rewards - Current offset: $_challengeRewardsOffset');
          
          if (loadMoreChallengeRewards) {
            // Filter out duplicates by checking if reward already exists
            // Use combination of id, serial_code, and challenge_id for uniqueness
            final existingKeys = _challengeRewards.map((r) => 
              '${r.id}_${r.serialCode ?? ''}_${r.challengeId ?? ''}'
            ).toSet();
            final uniqueNewRewards = newChallengeRewards.where((r) {
              final key = '${r.id}_${r.serialCode ?? ''}_${r.challengeId ?? ''}';
              return !existingKeys.contains(key);
            }).toList();
            print('Challenge Rewards - Existing keys count: ${existingKeys.length}');
            print('Challenge Rewards - New items: ${newChallengeRewards.length}');
            print('Challenge Rewards - Unique new items (after filtering duplicates): ${uniqueNewRewards.length}');
            _challengeRewards.addAll(uniqueNewRewards);
          } else {
            _challengeRewards = newChallengeRewards;
          }
          
          final newRedeemableRewards = (redeemableRewardsList as List)
              .map((json) => reward_model.Reward.fromJson(json))
              .toList();
          
          print('Redeemable Rewards - Load More: $loadMoreRedeemableRewards');
          print('Redeemable Rewards - Current list length: ${_redeemableRewards.length}');
          print('Redeemable Rewards - New items from API: ${newRedeemableRewards.length}');
          print('Redeemable Rewards - API offset used: $currentRedeemableOffset');
          
          if (loadMoreRedeemableRewards) {
            // Filter out duplicates
            final existingKeys = _redeemableRewards.map((r) => r.id.toString()).toSet();
            final uniqueNewRewards = newRedeemableRewards.where((r) => !existingKeys.contains(r.id.toString())).toList();
            print('Redeemable Rewards - Existing keys count: ${existingKeys.length}');
            print('Redeemable Rewards - Unique new items (after filtering duplicates): ${uniqueNewRewards.length}');
            _redeemableRewards.addAll(uniqueNewRewards);
            print('Redeemable Rewards - New list length after add: ${_redeemableRewards.length}');
          } else {
            _redeemableRewards = newRedeemableRewards;
            print('Redeemable Rewards - Initial load, list length: ${_redeemableRewards.length}');
          }
          
          // Update pagination info and offset AFTER adding items
          if (rewardsData['pagination'] != null) {
            if (rewardsData['pagination']['challenge_rewards'] != null) {
              final pagination = rewardsData['pagination']['challenge_rewards'];
              _challengeRewardsOffset = _challengeRewards.length;
              _hasMoreChallengeRewards = pagination['has_more'] ?? false;
              print('Challenge Rewards pagination updated: offset=$_challengeRewardsOffset, has_more=$_hasMoreChallengeRewards');
            }
            if (rewardsData['pagination']['redeemable_rewards'] != null) {
              final pagination = rewardsData['pagination']['redeemable_rewards'];
              _redeemableRewardsOffset = _redeemableRewards.length;
              _hasMoreRedeemableRewards = pagination['has_more'] ?? false;
              print('Redeemable Rewards pagination updated: offset=$_redeemableRewardsOffset, has_more=$_hasMoreRedeemableRewards, total_items=${_redeemableRewards.length}');
            } else {
              // Fallback: if no pagination info, check if we got less than limit
              if (newRedeemableRewards.length < _redeemableRewardsLimit) {
                _hasMoreRedeemableRewards = false;
                print('Redeemable Rewards - No pagination info, but got ${newRedeemableRewards.length} items (less than limit $_redeemableRewardsLimit), setting has_more=false');
              } else {
                // If we got exactly the limit, assume there might be more
                _hasMoreRedeemableRewards = true;
                print('Redeemable Rewards - No pagination info, got ${newRedeemableRewards.length} items (equal to limit $_redeemableRewardsLimit), setting has_more=true');
              }
              _redeemableRewardsOffset = _redeemableRewards.length;
            }
          } else {
            print('No pagination info found');
            // Fallback pagination logic
            if (newRedeemableRewards.length < _redeemableRewardsLimit) {
              _hasMoreRedeemableRewards = false;
            } else {
              _hasMoreRedeemableRewards = true;
            }
            _redeemableRewardsOffset = _redeemableRewards.length;
          }
        } else {
          // Fallback: if API returns flat array, separate by is_challenge_reward
          final allRewards = (rewardsData as List)
              .map((json) => reward_model.Reward.fromJson(json))
              .toList();
          if (loadMoreChallengeRewards) {
            _challengeRewards.addAll(allRewards.where((r) => r.isChallengeReward == true).toList());
          } else {
            _challengeRewards = allRewards.where((r) => r.isChallengeReward == true).toList();
          }
          if (loadMoreRedeemableRewards) {
            _redeemableRewards.addAll(allRewards.where((r) => r.isChallengeReward != true && r.canRedeem == true).toList());
          } else {
            _redeemableRewards = allRewards.where((r) => r.isChallengeReward != true && r.canRedeem == true).toList();
          }
        }
        _isLoadingRewards = false;
        _isLoadingMoreChallengeRewards = false;
        _isLoadingMoreRedeemableRewards = false;
      });
    } catch (e) {
      print('Error loading rewards: $e');
      setState(() {
        _isLoadingRewards = false;
        _isLoadingMoreChallengeRewards = false;
      });
    }
  }

  Future<void> _loadMoreChallengeRewards() async {
    if (!_isLoadingMoreChallengeRewards && _hasMoreChallengeRewards) {
      await _loadRewards(loadMoreChallengeRewards: true);
    }
  }

  Future<void> _loadMoreRedeemableRewards() async {
    if (!_isLoadingMoreRedeemableRewards && _hasMoreRedeemableRewards) {
      await _loadRewards(loadMoreRedeemableRewards: true);
    }
  }


  @override
  Widget build(BuildContext context) {
    const Color primaryYellow = Color(0xFFDBAB27); // Fine Gold

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100.0), // Further reduced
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
              SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0), // Minimal padding
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Back button and MY JUST-POINTS title row
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const HomeScreen()),
                          );
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                      ),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)?.myJustPoints ?? 'MY JUST-POINTS',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white, // Changed to white
                            fontSize: 20, // Increased size
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40), // Balance space for back button
                    ],
                  ),
                  const SizedBox(height: 2),
                  // Points display - centered
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 16, // Reduced
                        height: 16, // Reduced
                        decoration: BoxDecoration(
                          color: primaryYellow,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black, width: 1.5),
                        ),
                        child: const Center(
                          child: Text(
                            'US',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 6, // Reduced
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _isLoadingMember
                            ? '...'
                            : _formatPoints(_memberData?['just_points'] ?? 0),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 24, // Increased from 14
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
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
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Navigation Tabs - moved to body (below appBar)
                Container(
                  color: Colors.black.withOpacity(0.4), // Changed to dark semi-transparent to blend with background
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildTabButton(AppLocalizations.of(context)?.browse ?? 'BROWSE', 0),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTabButton(AppLocalizations.of(context)?.myVouchers ?? 'MY VOUCHERS', 1),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTabButton('VOUCHER STORE', 2),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 20), // Space for bottom nav
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                // Filter Buttons
                Container(
                  color: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildFilterButton(AppLocalizations.of(context)?.allCategories ?? 'All Categories'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildFilterButton(AppLocalizations.of(context)?.allBrands ?? 'All Brands'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Rewards grouped by type
                if (_selectedTab == 0) ...[
                  // Challenge Rewards Section
                  if (_challengeRewards.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        (AppLocalizations.of(context)?.challengeRewards ?? 'Challenge Rewards').toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white, // Changed to white
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _isLoadingRewards
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : Column(
                            children: [
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _challengeRewards.length,
                                itemBuilder: (context, index) {
                                  final reward = _challengeRewards[index];
                                  return _buildAllItemCard(reward);
                                },
                              ),
                              // Load More Button for Challenge Rewards
                              if (_hasMoreChallengeRewards && !_isLoadingMoreChallengeRewards)
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: ElevatedButton(
                                    onPressed: _loadMoreChallengeRewards,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black.withOpacity(0.4), // Changed to dark semi-transparent to blend with background
                                      foregroundColor: primaryYellow, // Changed to yellow text
                                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        side: BorderSide(color: primaryYellow.withOpacity(0.6), width: 2), // Yellow border
                                      ),
                                      elevation: 0, // Flat button
                                    ),
                                    child: const Text(
                                      'Load More',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              if (_isLoadingMoreChallengeRewards)
                                const Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFDBAB27)),
                                  ),
                                ),
                            ],
                          ),
                    const SizedBox(height: 24),
                  ],
                  // Redeemable Rewards Section
                  if (_redeemableRewards.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        (AppLocalizations.of(context)?.redeemableRewards ?? 'Redeemable Rewards').toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white, // Changed to white
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Redeemable Rewards Grid 2 columns
                    _isLoadingRewards
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : Column(
                            children: [
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 8.0,
                                  mainAxisSpacing: 8.0,
                                  childAspectRatio: 0.80, // Increased to make cards more compact (less height)
                                ),
                                itemCount: _redeemableRewards.length,
                                itemBuilder: (context, index) {
                                  final reward = _redeemableRewards[index];
                                  return _buildJustRewardCard(reward);
                                },
                              ),
                              // Load More Button for Redeemable Rewards
                              if (_hasMoreRedeemableRewards && !_isLoadingMoreRedeemableRewards)
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: ElevatedButton(
                                    onPressed: _loadMoreRedeemableRewards,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black.withOpacity(0.4), // Changed to dark semi-transparent to blend with background
                                      foregroundColor: primaryYellow, // Changed to yellow text
                                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        side: BorderSide(color: primaryYellow.withOpacity(0.6), width: 2), // Yellow border
                                      ),
                                      elevation: 0, // Flat button
                                    ),
                                    child: const Text(
                                      'Load More',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              if (_isLoadingMoreRedeemableRewards)
                                const Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFDBAB27)),
                                  ),
                                ),
                            ],
                          ),
                  ],
                  // Empty state
                  if (!_isLoadingRewards && _challengeRewards.isEmpty && _redeemableRewards.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Text(
                          AppLocalizations.of(context)?.noRewardsAvailable ?? 'No rewards available',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                ] else if (_selectedTab == 1) ...[
                  // MY VOUCHERS content
                  MyVouchersList(),
                ] else ...[
                  // VOUCHER STORE content
                  VoucherStoreList(),
                ],
                      ],
                    ),
                  ),
                ),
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

  Widget _buildTabButton(String label, int index) {
    const Color primaryYellow = Color(0xFFDBAB27); // Fine Gold
    bool isSelected = _selectedTab == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0), // Further reduced
        decoration: const BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.all(Radius.zero),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 11, // Further reduced
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
                letterSpacing: 0.3, // Reduced
              ),
              textAlign: TextAlign.center,
            ),
            if (isSelected)
              Container(
                margin: const EdgeInsets.only(top: 2), // Further reduced
                height: 2,
                width: double.infinity,
                color: primaryYellow, // Changed to yellow to match theme
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton(String label) {
    return GestureDetector(
      onTap: () async {
        final l10n = AppLocalizations.of(context);
      if (label == (l10n?.allCategories ?? 'All Categories')) {
          // Navigate to Reward Brand screen (Categories)
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const RewardBrandScreen(),
            ),
          );
        } else if (label == (l10n?.allBrands ?? 'All Brands')) {
          // Navigate to All Rewards screen
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AllRewardsScreen(),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 16.0),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildJustRewardCard(reward_model.Reward reward) {
    const Color primaryYellow = Color(0xFFDBAB27); // Fine Gold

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
          height: 210, // Fixed height untuk semua card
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
                  child: _buildRewardStatusBadge(reward),
                ),
              ],
            ),
            // Area informasi - compact container (no extra space)
            Padding(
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
          ],
        ),
      ),
    );
  }

  Widget _buildAllItemCard(reward_model.Reward reward) {
    const Color primaryYellow = Color(0xFFDBAB27); // Fine Gold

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
        margin: const EdgeInsets.only(bottom: 12.0, left: 16.0, right: 16.0),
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
        child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image - fixed size
          Stack(
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: reward.image != null && reward.image!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: reward.image!,
                        fit: BoxFit.cover,
                        width: 100,
                        height: 100,
                        placeholder: (context, url) => Container(
                          width: 100,
                          height: 100,
                          color: Colors.grey[200],
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 100,
                          height: 100,
                          color: Colors.grey[200],
                          child: const Center(
                            child: Icon(Icons.restaurant_menu, color: Colors.grey, size: 30),
                          ),
                        ),
                      )
                    : Container(
                        width: 100,
                        height: 100,
                        color: Colors.grey[200],
                        child: const Center(
                          child: Icon(Icons.restaurant_menu, color: Colors.grey, size: 30),
                        ),
                      ),
              ),
              // Badge untuk status redeem
              Positioned(
                top: 4,
                right: 4,
                child: _buildRewardStatusBadge(reward, isSmall: true),
              ),
            ],
          ),
          // Info - fixed height container
          Expanded(
            child: SizedBox(
              height: 100, // Fixed height sesuai dengan image
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12.0, 8.0, 12.0, 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Category/Restaurant name
                    if (reward.categoryDisplay != null && reward.categoryDisplay!.isNotEmpty)
                      Text(
                        reward.categoryDisplay!.toUpperCase(),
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
                    if (reward.categoryDisplay != null && reward.categoryDisplay!.isNotEmpty)
                      const SizedBox(height: 4),
                    // Item name - Fixed height
                    SizedBox(
                      height: 32, // Fixed height untuk 2 lines
                      child: Text(
                        reward.itemName.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 12,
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
                        fontSize: 12,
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
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildBottomNavItem(IconData icon, String label, int index) {
    const Color primaryYellow = Color(0xFFDBAB27); // Fine Gold
    bool isSelected = _selectedIndex == index;
    bool isNotification = index == 4;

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
    const Color primaryYellow = Color(0xFFDBAB27); // Fine Gold
    bool isSelected = _selectedIndex == 2;

    return GestureDetector(
      onTap: () {
        // Already on REWARD page
        setState(() {
          _selectedIndex = 2;
        });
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
    );
  }

  Widget _buildRewardStatusBadge(reward_model.Reward reward, {bool isSmall = false}) {
    String badgeText;
    Color badgeColor;
    
    // Priority: expired > redeemed > can redeem > not enough points
    if (reward.isChallengeReward) {
      if (reward.isExpired) {
        badgeText = 'EXPIRED';
        badgeColor = Colors.red;
      } else if (reward.rewardRedeemedAt != null) {
        badgeText = 'SUDAH DI REDEEM';
        badgeColor = Colors.orange;
      } else if (reward.canRedeem) {
        badgeText = AppLocalizations.of(context)?.canRedeem ?? 'REDEEMABLE';
        badgeColor = Colors.green;
      } else {
        badgeText = AppLocalizations.of(context)?.notEnoughPoints ?? 'NOT ENOUGH POINTS';
        badgeColor = Colors.grey[600]!;
      }
    } else {
      // Regular reward
      if (reward.canRedeem) {
        badgeText = AppLocalizations.of(context)?.canRedeem ?? 'REDEEMABLE';
        badgeColor = Colors.green;
      } else {
        badgeText = AppLocalizations.of(context)?.notEnoughPoints ?? 'NOT ENOUGH POINTS';
        badgeColor = Colors.grey[600]!;
      }
    }
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 6 : 8, 
        vertical: isSmall ? 3 : 4
      ),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(isSmall ? 10 : 12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: isSmall ? 3 : 4,
            offset: Offset(0, isSmall ? 1 : 2),
          ),
        ],
      ),
      child: Text(
        badgeText,
        style: TextStyle(
          color: Colors.white,
          fontSize: isSmall ? 7 : 8,
          fontWeight: FontWeight.bold,
          letterSpacing: isSmall ? 0.3 : 0.5,
        ),
      ),
    );
  }
}

