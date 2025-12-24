import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import 'home_screen.dart';
import 'brands_screen.dart';
import 'rewards_screen.dart';
import 'whats_on_detail_screen.dart';
import 'notifications_screen.dart';

class WhatsOnScreen extends StatefulWidget {
  const WhatsOnScreen({super.key});

  @override
  State<WhatsOnScreen> createState() => _WhatsOnScreenState();
}

class _WhatsOnScreenState extends State<WhatsOnScreen> with TickerProviderStateMixin {
  int _selectedIndex = 3; // WHAT'S ON tab is selected
  int _unreadNotificationCount = 0;
  late AnimationController _rewardAnimationController;
  late Animation<double> _rewardBounceAnimation;
  
  List<Map<String, dynamic>> _whatsOnData = [];
  bool _isLoading = true;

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
    
    _loadWhatsOn();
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

  Future<void> _loadWhatsOn() async {
    try {
      final data = await ApiService.getWhatsOn();
      setState(() {
        _whatsOnData = data;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading What\'s On: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yy', 'en_US').format(date).toUpperCase();
    } catch (e) {
      return '';
    }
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
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: const Center(
                      child: Text(
                        "WHAT'S ON",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                  ),
                ],
              ),
              ),
              // Main Content
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : _whatsOnData.isEmpty
                        ? const Center(
                            child: Text(
                              'No What\'s On items available',
                              style: TextStyle(color: Colors.white),
                            ),
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: _whatsOnData.map((categoryData) {
                                final category = categoryData['category'] as Map<String, dynamic>;
                                final items = categoryData['items'] as List<dynamic>;
                                
                                if (items.isEmpty) {
                                  return const SizedBox.shrink();
                                }

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Category Title
                                    Text(
                                      category['name']?.toString().toUpperCase() ?? '',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    // Items
                                    Builder(
                                      builder: (context) {
                                        // Separate featured and non-featured
                                        final featuredItems = items.where((i) => i['is_featured'] == true).toList();
                                        final nonFeaturedItems = items.where((i) => i['is_featured'] != true).toList();
                                        
                                        final List<Widget> widgets = [];
                                        
                                        // Featured items: full width (1 line row)
                                        for (var item in featuredItems) {
                                          widgets.add(
                                            Padding(
                                              padding: const EdgeInsets.only(bottom: 12.0),
                                              child: InkWell(
                                                onTap: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) => WhatsOnDetailScreen(
                                                        item: item as Map<String, dynamic>,
                                                      ),
                                                    ),
                                                  );
                                                },
                                                borderRadius: BorderRadius.circular(12),
                                                child: _buildFeaturedCard(item as Map<String, dynamic>),
                                              ),
                                            ),
                                          );
                                        }
                                        
                                        // Non-featured items: 2 columns (2 line row)
                                        for (int i = 0; i < nonFeaturedItems.length; i += 2) {
                                          final item1 = nonFeaturedItems[i] as Map<String, dynamic>;
                                          final item2 = i + 1 < nonFeaturedItems.length
                                              ? nonFeaturedItems[i + 1] as Map<String, dynamic>
                                              : null;
                                          
                                          widgets.add(
                                            Padding(
                                              padding: const EdgeInsets.only(bottom: 12.0),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: InkWell(
                                                      onTap: () {
                                                        Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                            builder: (context) => WhatsOnDetailScreen(
                                                              item: item1,
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                      borderRadius: BorderRadius.circular(12),
                                                      child: _buildNonFeaturedCard(item1),
                                                    ),
                                                  ),
                                                  if (item2 != null) ...[
                                                    const SizedBox(width: 12),
                                                    Expanded(
                                                      child: InkWell(
                                                        onTap: () {
                                                          Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (context) => WhatsOnDetailScreen(
                                                                item: item2,
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                        borderRadius: BorderRadius.circular(12),
                                                        child: _buildNonFeaturedCard(item2),
                                                      ),
                                                    ),
                                                  ] else
                                                    const Expanded(child: SizedBox()),
                                                ],
                                              ),
                                            ),
                                          );
                                        }
                                        
                                        return Column(children: widgets);
                                      },
                                    ),
                                    const SizedBox(height: 24),
                                  ],
                                );
                              }).toList(),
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
                _buildNavItem(Icons.home, 'HOME', 0),
                _buildNavItem(Icons.store, 'BRAND', 1),
                const SizedBox(width: 60), // Space for floating REWARD button
                _buildNavItem(Icons.calendar_today, "WHAT'S ON", 3),
                _buildNavItem(Icons.notifications, 'NOTIF', 4),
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

  // Featured Card (Full Width)
  Widget _buildFeaturedCard(Map<String, dynamic> item) {
    const Color primaryYellow = Color(0xFFDBAB27);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomLeft: Radius.circular(12),
            ),
            child: Container(
              width: 120,
              height: 150,
              color: Colors.grey[200],
              child: item['image'] != null && item['image'].toString().isNotEmpty
                  ? Image.network(
                      item['image'].toString(),
                      fit: BoxFit.cover,
                      width: 120,
                      height: 150,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.event,
                          size: 60,
                          color: Colors.grey,
                        );
                      },
                    )
                  : const Icon(
                      Icons.event,
                      size: 60,
                      color: Colors.grey,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['title']?.toString().toUpperCase() ?? '',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item['published_at'] != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _formatDate(item['published_at']?.toString()),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ],
                  if (item['content'] != null && item['content'].toString().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      item['content'].toString(),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Non-Featured Card (Half Width - 2 columns)
  Widget _buildNonFeaturedCard(Map<String, dynamic> item) {
    const Color primaryYellow = Color(0xFFDBAB27);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
        children: [
          // Image
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Container(
              width: double.infinity,
              height: 120,
              color: Colors.grey[200],
              child: item['image'] != null && item['image'].toString().isNotEmpty
                  ? Image.network(
                      item['image'].toString(),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 120,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.restaurant_menu,
                          size: 40,
                          color: Colors.grey,
                        );
                      },
                    )
                  : const Icon(
                      Icons.restaurant_menu,
                      size: 40,
                      color: Colors.grey,
                    ),
            ),
          ),
          // Info
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title']?.toString().toUpperCase() ?? '',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item['published_at'] != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _formatDate(item['published_at']?.toString()),
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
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
          // Already on WHAT'S ON page
          setState(() {
            _selectedIndex = index;
          });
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
          ),
        );
      },
    );
  }
}
