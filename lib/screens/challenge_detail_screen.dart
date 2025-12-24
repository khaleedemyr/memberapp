import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../models/challenge.dart' as challenge_model;
import '../l10n/app_localizations.dart';
import 'home_screen.dart';
import 'brands_screen.dart';
import 'rewards_screen.dart';
import 'whats_on_screen.dart';
import 'notifications_screen.dart';

class ChallengeDetailScreen extends StatefulWidget {
  final int challengeId;

  const ChallengeDetailScreen({
    super.key,
    required this.challengeId,
  });

  @override
  State<ChallengeDetailScreen> createState() => _ChallengeDetailScreenState();
}

class _ChallengeDetailScreenState extends State<ChallengeDetailScreen> {
  challenge_model.Challenge? _challenge;
  bool _isLoading = true;
  bool _isStarting = false;
  bool _isRefreshing = false;
  bool _isClaiming = false;
  int _selectedIndex = 2; // REWARD tab is selected by default
  int _unreadNotificationCount = 0;

  @override
  void initState() {
    super.initState();
    _loadChallengeDetail();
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

  Future<void> _loadChallengeDetail() async {
    try {
      // Get auth token if user is logged in
      final token = await AuthService.getUserToken();
      final challengeData = await ApiService.getChallengeDetail(widget.challengeId, authToken: token);
      if (challengeData != null) {
      setState(() {
        _challenge = challenge_model.Challenge.fromJson(challengeData);
        _isLoading = false;
      });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading challenge detail: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _startChallenge() async {
    try {
      final token = await AuthService.getUserToken();
      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please login to start challenge')),
        );
        return;
      }

      setState(() {
        _isStarting = true;
      });

      final result = await ApiService.startChallenge(widget.challengeId, authToken: token);
      
      if (result['success'] == true) {
        // Reload challenge detail to get updated progress
        await _loadChallengeDetail();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Challenge started successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        // Check if challenge already started
        if (result['message']?.toString().toLowerCase().contains('already started') == true) {
          // Challenge already started, reload to get progress
          await _loadChallengeDetail();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Challenge already started'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to start challenge'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Error starting challenge: $e');
      // If error contains "already started", reload challenge
      if (e.toString().toLowerCase().contains('already started')) {
        await _loadChallengeDetail();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isStarting = false;
      });
    }
  }

  Future<void> _claimReward({int? selectedItemId}) async {
    try {
      final token = await AuthService.getUserToken();
      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please login to claim reward')),
        );
        return;
      }

      setState(() {
        _isClaiming = true;
      });

      final result = await ApiService.claimChallengeReward(
        widget.challengeId,
        authToken: token,
        selectedItemId: selectedItemId,
      );
      
      if (result['success'] == true) {
        // Reload challenge detail to get updated reward status
        await _loadChallengeDetail();
        
        // Check if reward type is point, and refresh member profile to update points
        final rules = _challenge?.rules;
        final responseData = result['data'];
        if (rules != null && rules['reward_type'] == 'point') {
          // If response includes total_points, we can use it directly
          // Otherwise, refresh member profile to get updated points
          if (responseData != null && responseData['total_points'] != null) {
            print('Point reward claimed. New total points: ${responseData['total_points']}');
            // Points are already updated in backend, will be reflected when user returns to home screen
          } else {
            // Fallback: refresh member profile to get updated points
            try {
              final token = await AuthService.getUserToken();
              if (token != null) {
                final profile = await ApiService.getProfile(authToken: token);
                if (profile['success'] == true && profile['data'] != null) {
                  print('Member profile refreshed after point reward claim');
                }
              }
            } catch (e) {
              print('Error refreshing member profile after claim: $e');
              // Don't show error to user, just log it
            }
          }
        }
        
        // Reload rewards screen if needed
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reward claimed successfully! Check your rewards.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to claim reward'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Error claiming reward: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isClaiming = false;
      });
    }
  }

  Future<void> _showItemSelectionDialog() async {
    if (_challenge == null || _challenge!.rules == null) return;
    
    final rules = _challenge!.rules!;
    final rewardType = rules['reward_type'];
    final rewardItemSelection = rules['reward_item_selection'] ?? 'all';
    
    // Only show dialog if reward type is item and selection mode is single
    if (rewardType != 'item' || rewardItemSelection != 'single') {
      // If not single mode, claim directly
      await _claimReward();
      return;
    }
    
    // Get reward items
    List<Map<String, dynamic>> rewardItems = [];
    if (rules.containsKey('reward_items') && rules['reward_items'] != null) {
      rewardItems = List<Map<String, dynamic>>.from(rules['reward_items']);
    } else if (rules.containsKey('reward_value')) {
      // Fallback: if reward_items not available, use reward_value
      final rewardValue = rules['reward_value'];
      if (rewardValue is List) {
        // We need to fetch item details, but for now show IDs
        for (var itemId in rewardValue) {
          rewardItems.add({
            'id': itemId,
            'name': 'Item ID: $itemId',
          });
        }
      }
    }
    
    if (rewardItems.isEmpty) {
      // No items to select, claim directly
      await _claimReward();
      return;
    }
    
    // Show dialog to select item
    final selectedItem = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Pilih Reward',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: rewardItems.length,
              itemBuilder: (context, index) {
                final item = rewardItems[index];
                return ListTile(
                  title: Text(
                    item['name'] ?? 'Unknown Item',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: item['description'] != null
                      ? Text(
                          item['description'],
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        )
                      : null,
                  onTap: () {
                    Navigator.of(context).pop(item);
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  tileColor: Colors.grey[100],
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Batal'),
            ),
          ],
        );
      },
    );
    
    if (selectedItem != null) {
      final selectedItemId = selectedItem['id'];
      if (selectedItemId != null) {
        await _claimReward(selectedItemId: selectedItemId as int);
      }
    }
  }

  Future<void> _refreshProgress() async {
    try {
      final token = await AuthService.getUserToken();
      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please login to refresh progress')),
        );
        return;
      }

      setState(() {
        _isRefreshing = true;
      });

      final result = await ApiService.refreshChallengeProgress(widget.challengeId, authToken: token);
      
      if (result['success'] == true) {
        // Reload challenge detail to get updated progress
        await _loadChallengeDetail();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Progress updated!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to refresh progress'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Error refreshing progress: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isRefreshing = false;
      });
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day} ${_getMonthName(date.month)} ${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryYellow = Color(0xFFDBAB27);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60.0),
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
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Text(
                    'CHALLENGE DETAIL',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 48                ),
              ],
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
          _isLoading
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : _challenge == null
                  ? const Center(
                      child: Text(
                        'Challenge not found',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Challenge Image
                            if (_challenge!.image != null && _challenge!.image!.isNotEmpty)
                              Container(
                                width: double.infinity,
                                height: 200,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: CachedNetworkImage(
                                    imageUrl: _challenge!.image!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: 200,
                                    placeholder: (context, url) => Container(
                                      color: Colors.grey[200],
                                      child: const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) => Container(
                                      color: Colors.grey[200],
                                      child: const Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.image_not_supported, color: Colors.grey, size: 50),
                                            SizedBox(height: 10),
                                            Text(
                                              'Image not available',
                                              style: TextStyle(color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            else
                              Container(
                                width: double.infinity,
                                height: 200,
                                decoration: BoxDecoration(
                                  color: primaryYellow,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.emoji_events,
                                    size: 80,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 24),
                            // Challenge Title
                            Text(
                              _challenge!.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Valid Until
                            if (_challenge!.validUntil != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: primaryYellow.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _challenge!.validUntil!,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 24),
                            // Start Button / Progress Status
                            _buildStartButtonOrStatus(),
                            const SizedBox(height: 24),
                            // Description
                            if (_challenge!.description != null && _challenge!.description!.isNotEmpty) ...[
                              const Text(
                                'DESCRIPTION',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _challenge!.description!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                            // Points Reward
                            if (_challenge!.pointsReward != null && _challenge!.pointsReward! > 0) ...[
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.grey[800]!.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey[600]!.withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.stars,
                                      color: primaryYellow,
                                      size: 32,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'POINTS REWARD',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${_challenge!.pointsReward} JUST-POINT',
                                            style: TextStyle(
                                              color: primaryYellow,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            // Challenge Outlet Information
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
                                  Builder(
                                    builder: (context) {
                                      // If outlets list is not empty, show specific outlets
                                      if (_challenge!.challengeOutlets.isNotEmpty) {
                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: _challenge!.challengeOutlets.map((outlet) {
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
                            const SizedBox(height: 24),
                            // Rules (if available)
                            if (_challenge!.rules != null && _challenge!.rules!.isNotEmpty) ...[
                              const Text(
                                'CHALLENGE RULES',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: _buildRulesContent(_challenge!.rules!),
                              ),
                            ],
                            const SizedBox(height: 80), // Space for bottom nav
                          ],
                        ),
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

  Widget _buildStartButtonOrStatus() {
    const Color primaryYellow = Color(0xFFDBAB27);
    final progress = _challenge?.progress;
    
    // If no progress or progress is empty, show start button
    // Progress is considered empty if it doesn't have started_at
    if (progress == null || 
        progress.isEmpty || 
        (progress['started_at'] == null && progress['is_completed'] != true)) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _isStarting ? null : _startChallenge,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[800]!.withOpacity(0.7),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: Colors.grey[600]!.withOpacity(0.5),
                width: 1,
              ),
            ),
            elevation: 2,
          ),
          child: _isStarting
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.play_arrow, size: 24, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'START CHALLENGE',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
      );
    }

    // If progress exists, show attractive progress display
    final isCompleted = progress['is_completed'] == true;
    final rewardClaimed = progress['reward_claimed'] == true;
    final isRewardExpired = progress['is_reward_expired'] == true;
    final canClaimReward = progress['can_claim_reward'] == true;
    final startedAt = progress['started_at'] as String?;
    final completedAt = progress['completed_at'] as String?;
    final rewardExpiresAt = progress['reward_expires_at'] as String?;
    final progressData = progress['progress_data'] as Map<String, dynamic>?;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isCompleted
              ? [Colors.black.withOpacity(0.4), Colors.grey[900]!.withOpacity(0.5)]
              : [primaryYellow.withOpacity(0.1), primaryYellow.withOpacity(0.2)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted ? Colors.green[400]!.withOpacity(0.6) : primaryYellow.withOpacity(0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isCompleted ? Colors.green : primaryYellow,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isCompleted ? Icons.check_circle : Icons.trending_up,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCompleted ? 'CHALLENGE COMPLETED!' : 'CHALLENGE IN PROGRESS',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isCompleted ? Colors.green[300] : primaryYellow,
                        ),
                      ),
                      if (startedAt != null)
                        Text(
                          'Started: ${_formatDate(startedAt)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[400],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              if (!isCompleted)
                IconButton(
                  icon: _isRefreshing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(Icons.refresh, color: primaryYellow),
                  onPressed: _isRefreshing ? null : _refreshProgress,
                  tooltip: 'Refresh Progress',
                ),
            ],
          ),
          const SizedBox(height: 20),
          // Progress Bar Section
          if (!isCompleted && progressData != null) ...[
            _buildAttractiveProgressBar(progressData, _challenge!),
            const SizedBox(height: 16),
          ],
          // Completed Status
          if (isCompleted) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green[400]!.withOpacity(0.4)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.celebration, color: primaryYellow, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Congratulations!',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'You completed this challenge!',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[300],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (completedAt != null) ...[
                    const SizedBox(height: 12),
                    _buildStatusRow('Completed on', _formatDate(completedAt)),
                  ],
                  if (rewardExpiresAt != null) ...[
                    const SizedBox(height: 8),
                    _buildStatusRow(
                      'Reward expires',
                      _formatDate(rewardExpiresAt),
                      isExpired: isRewardExpired,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Claim Reward Button (if can claim)
            if (canClaimReward && !rewardClaimed && !isRewardExpired) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isClaiming ? null : _showItemSelectionDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryYellow,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                  ),
                  child: _isClaiming
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.card_giftcard, size: 24),
                            SizedBox(width: 8),
                            Text(
                              'CLAIM REWARD',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Reward Status
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isRewardExpired
                    ? Colors.red[900]!.withOpacity(0.3)
                    : rewardClaimed
                        ? Colors.green[900]!.withOpacity(0.3)
                        : canClaimReward
                            ? primaryYellow.withOpacity(0.2)
                            : Colors.grey[800]!.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isRewardExpired
                      ? Colors.red[400]!.withOpacity(0.4)
                      : rewardClaimed
                          ? Colors.green[400]!.withOpacity(0.4)
                          : canClaimReward
                              ? primaryYellow.withOpacity(0.4)
                              : Colors.grey[600]!.withOpacity(0.4),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isRewardExpired
                        ? Icons.error_outline
                        : rewardClaimed
                            ? Icons.check_circle
                            : canClaimReward
                                ? Icons.card_giftcard
                                : Icons.info_outline,
                    color: isRewardExpired
                        ? Colors.red[300]
                        : rewardClaimed
                            ? Colors.green[300]
                            : canClaimReward
                                ? primaryYellow
                                : Colors.grey[400],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isRewardExpired
                          ? 'Reward has expired'
                          : rewardClaimed
                              ? 'Reward already claimed'
                              : canClaimReward
                                  ? 'Reward available to claim'
                                  : 'Reward not available',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isRewardExpired
                            ? Colors.red[300]
                            : rewardClaimed
                                ? Colors.green[300]
                                : canClaimReward
                                    ? Colors.white
                                    : Colors.grey[300],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusRow(String label, String value, {bool isExpired = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[300],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isExpired ? Colors.red[300] : Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildAttractiveProgressBar(Map<String, dynamic> progressData, challenge_model.Challenge challenge) {
    const Color primaryYellow = Color(0xFFDBAB27);
    final rules = challenge.rules ?? {};
    final challengeType = challenge.challengeTypeId;
    
    if (challengeType == 'spending') {
      // Spending-based progress
      // Ensure values are numeric (convert from String if needed)
      final minAmountValue = rules['min_amount'];
      final currentSpendingValue = progressData['spending'];
      
      final minAmount = minAmountValue is String 
          ? double.tryParse(minAmountValue) ?? 0.0
          : (minAmountValue is num ? minAmountValue.toDouble() : 0.0);
      final currentSpending = currentSpendingValue is String
          ? double.tryParse(currentSpendingValue) ?? 0.0
          : (currentSpendingValue is num ? currentSpendingValue.toDouble() : 0.0);
      
      final percentage = minAmount > 0 ? (currentSpending / minAmount * 100).clamp(0.0, 100.0) : 0.0;
      final remaining = (minAmount - currentSpending).clamp(0.0, minAmount);
      
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.shopping_cart, color: primaryYellow, size: 24),
                    const SizedBox(width: 8),
                    const Text(
                      'Spending Progress',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: primaryYellow.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${percentage.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryYellow,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Progress Bar
            Stack(
              children: [
                Container(
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: percentage / 100,
                  child: Container(
                    height: 24,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryYellow, primaryYellow.withOpacity(0.8)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: primaryYellow.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Amount Display
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rp ${_formatCurrency(currentSpending)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      percentage >= 100 ? 'Target Reached!' : 'Remaining',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      percentage >= 100
                          ? '✓'
                          : 'Rp ${_formatCurrency(remaining)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: percentage >= 100 ? Colors.green : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Target: Rp ${_formatCurrency(minAmount)}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    } else if (challengeType == 'product') {
      // Product-based progress
      // Ensure values are numeric (convert from String if needed)
      final quantityRequiredValue = rules['quantity_required'];
      final totalQuantityValue = progressData['total_quantity'];
      
      final quantityRequired = quantityRequiredValue is String
          ? int.tryParse(quantityRequiredValue) ?? 1
          : (quantityRequiredValue is num ? quantityRequiredValue.toInt() : 1);
      final totalQuantity = totalQuantityValue is String
          ? int.tryParse(totalQuantityValue) ?? 0
          : (totalQuantityValue is num ? totalQuantityValue.toInt() : 0);
      
      final percentage = quantityRequired > 0 ? (totalQuantity / quantityRequired * 100).clamp(0.0, 100.0) : 0.0;
      final remaining = (quantityRequired - totalQuantity).clamp(0, quantityRequired);
      
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.shopping_bag, color: primaryYellow, size: 24),
                    const SizedBox(width: 8),
                    const Text(
                      'Product Progress',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: primaryYellow.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${percentage.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryYellow,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Progress Bar
            Stack(
              children: [
                Container(
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: percentage / 100,
                  child: Container(
                    height: 24,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryYellow, primaryYellow.withOpacity(0.8)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: primaryYellow.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Quantity Display
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$totalQuantity items',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      percentage >= 100 ? 'Target Reached!' : 'Remaining',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      percentage >= 100
                          ? '✓'
                          : '$remaining items',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: percentage >= 100 ? Colors.green : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Target: $quantityRequired items',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildProgressData(Map<String, dynamic> progressData, challenge_model.Challenge challenge) {
    // This method is kept for backward compatibility but not used in new design
    return _buildAttractiveProgressBar(progressData, challenge);
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0';
    // Handle String, int, double, or num types
    final numValue = amount is String
        ? (double.tryParse(amount) ?? 0.0).toInt()
        : (amount is int
            ? amount
            : (amount is double
                ? amount.toInt()
                : (amount is num ? amount.toInt() : 0)));
    return numValue.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  Widget _buildRulesContent(Map<String, dynamic> rules) {
    List<Widget> ruleItems = [];

    // Minimum Spending
    if (rules.containsKey('min_amount') && rules['min_amount'] != null) {
      final amount = rules['min_amount'];
      // Convert to numeric value first
      final numAmount = amount is String
          ? (double.tryParse(amount) ?? 0.0)
          : (amount is int
              ? amount.toDouble()
              : (amount is double
                  ? amount
                  : (amount is num ? amount.toDouble() : 0.0)));
      final formattedAmount = numAmount > 0
          ? (numAmount / 1000).toStringAsFixed(0) + 'K'
          : '0';
      ruleItems.add(
        _buildRuleItem(
          icon: Icons.shopping_cart,
          label: 'Minimum Spending',
          value: 'Rp ${formattedAmount.replaceAll('.0', '')}',
        ),
      );
    }

    // Reward Type
    if (rules.containsKey('reward_type') && rules['reward_type'] != null) {
      final rewardType = rules['reward_type'].toString();
      String rewardTypeLabel = rewardType;
      if (rewardType == 'points') {
        rewardTypeLabel = 'Points';
      } else if (rewardType == 'item') {
        rewardTypeLabel = 'Item';
      } else if (rewardType == 'voucher') {
        rewardTypeLabel = 'Voucher';
      }
      ruleItems.add(
        _buildRuleItem(
          icon: Icons.card_giftcard,
          label: 'Reward Type',
          value: rewardTypeLabel,
        ),
      );
    }

    // Reward Value
    if (rules.containsKey('reward_value') && rules['reward_value'] != null) {
      // Check if reward_items or reward_vouchers exist (enriched data)
      if (rules.containsKey('reward_items') && rules['reward_items'] != null) {
        // Item rewards with names
        final rewardItems = rules['reward_items'] as List;
        if (rewardItems.isNotEmpty) {
          final itemNames = rewardItems.map((item) => item['name'] ?? 'Unknown Item').join(', ');
          ruleItems.add(
            _buildRuleItem(
              icon: Icons.stars,
              label: 'Reward Items',
              value: itemNames,
            ),
          );
        }
      } else if (rules.containsKey('reward_vouchers') && rules['reward_vouchers'] != null) {
        // Voucher rewards with names
        final rewardVouchers = rules['reward_vouchers'] as List;
        if (rewardVouchers.isNotEmpty) {
          final voucherNames = rewardVouchers.map((voucher) => voucher['name'] ?? 'Unknown Voucher').join(', ');
          ruleItems.add(
            _buildRuleItem(
              icon: Icons.stars,
              label: 'Reward Vouchers',
              value: voucherNames,
            ),
          );
        }
      } else {
        // Fallback to original reward_value
        final rewardValue = rules['reward_value'];
        if (rewardValue is List) {
          ruleItems.add(
            _buildRuleItem(
              icon: Icons.stars,
              label: 'Reward Value',
              value: rewardValue.join(', '),
            ),
          );
        } else {
          ruleItems.add(
            _buildRuleItem(
              icon: Icons.stars,
              label: 'Reward Value',
              value: rewardValue.toString(),
            ),
          );
        }
      }
    }

    // Products for product-based challenge
    if (rules.containsKey('product_items') && rules['product_items'] != null) {
      final productItems = rules['product_items'] as List;
      if (productItems.isNotEmpty) {
        final productNames = productItems.map((item) => item['name'] ?? 'Unknown Product').join(', ');
        ruleItems.add(
          _buildRuleItem(
            icon: Icons.shopping_bag,
            label: 'Products',
            value: productNames,
          ),
        );
      }
    }

    // Quantity Required for product-based challenge
    if (rules.containsKey('quantity_required') && rules['quantity_required'] != null) {
      ruleItems.add(
        _buildRuleItem(
          icon: Icons.numbers,
          label: 'Quantity Required',
          value: rules['quantity_required'].toString(),
        ),
      );
    }

    // Immediate
    if (rules.containsKey('immediate') && rules['immediate'] != null) {
      final immediate = rules['immediate'];
      ruleItems.add(
        _buildRuleItem(
          icon: Icons.flash_on,
          label: 'Reward Delivery',
          value: immediate == true || immediate == 'true' || immediate == 1
              ? 'Immediate'
              : 'Delayed',
        ),
      );
    }

    // If no rules found, show default message
    if (ruleItems.isEmpty) {
      return const Text(
        'No specific rules defined for this challenge.',
        style: TextStyle(
          color: Colors.black87,
          fontSize: 14,
          height: 1.5,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: ruleItems,
    );
  }

  Widget _buildRuleItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: Colors.black87,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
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
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const BrandsScreen(),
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
    );
  }
}

