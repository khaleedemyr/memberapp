import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import 'home_screen.dart';
import 'brands_screen.dart';
import 'rewards_screen.dart';
import 'whats_on_screen.dart';
import 'notifications_screen.dart';

class TermsConditionsScreen extends StatefulWidget {
  const TermsConditionsScreen({super.key});

  @override
  State<TermsConditionsScreen> createState() => _TermsConditionsScreenState();
}

class _TermsConditionsScreenState extends State<TermsConditionsScreen> with TickerProviderStateMixin {
  Map<String, dynamic>? _data;
  bool _isLoading = true;
  
  int _selectedIndex = 2; // REWARD tab is selected
  int _unreadNotificationCount = 0;
  late AnimationController _rewardAnimationController;
  late Animation<double> _rewardBounceAnimation;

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
    _loadTermsConditions();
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

  @override
  void dispose() {
    _rewardAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadTermsConditions() async {
    try {
      final data = await ApiService.getTermsConditions();
      setState(() {
        _data = data;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading Terms & Conditions: $e');
      setState(() {
        _isLoading = false;
      });
    }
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
                                'TERMS & CONDITIONS',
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
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : _data == null
                        ? const Center(
                            child: Text(
                              'No Terms & Conditions available',
                              style: TextStyle(color: Colors.white),
                            ),
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Title
                                Text(
                                  _data!['title']?.toString().toUpperCase() ?? 'TERMS & CONDITIONS',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                // Content (HTML) with separators
                                _buildContentWithSeparators(_data!['content']?.toString() ?? ''),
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
                    color: isSelected ? primaryYellow : Colors.black,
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

  Widget _buildContentWithSeparators(String htmlContent) {
    // Parse HTML content and add separators between sections
    // Split by h2 tags to identify sections
    final regex = RegExp(r'(<h2[^>]*>.*?</h2>)', dotAll: true);
    final matches = regex.allMatches(htmlContent);
    
    if (matches.isEmpty) {
      // No h2 tags found, render as is
      return HtmlWidget(
        htmlContent,
        textStyle: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.normal,
          height: 1.6,
          letterSpacing: 0.2,
        ),
      );
    }
    
    // Build list of sections
    final List<Widget> widgets = [];
    int lastIndex = 0;
    
    for (int i = 0; i < matches.length; i++) {
      final match = matches.elementAt(i);
      
      // Add content before this h2 (if any)
      if (match.start > lastIndex) {
        final beforeContent = htmlContent.substring(lastIndex, match.start).trim();
        if (beforeContent.isNotEmpty) {
          widgets.add(
            HtmlWidget(
              beforeContent,
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.normal,
                height: 1.6,
                letterSpacing: 0.2,
              ),
            ),
          );
        }
      }
      
      // Add separator before h2 (except for the first one)
      if (i > 0) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: CustomPaint(
              painter: DottedLinePainter(),
              size: const Size(double.infinity, 1),
            ),
          ),
        );
      }
      
      // Add h2 and content until next h2 or end
      final nextMatch = i + 1 < matches.length ? matches.elementAt(i + 1) : null;
      final sectionEnd = nextMatch?.start ?? htmlContent.length;
      final sectionContent = htmlContent.substring(match.start, sectionEnd).trim();
      
      if (sectionContent.isNotEmpty) {
        widgets.add(
          HtmlWidget(
            sectionContent,
            textStyle: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.normal,
              height: 1.6,
              letterSpacing: 0.2,
            ),
          ),
        );
      }
      
      lastIndex = match.end;
    }
    
    // Add remaining content after last h2
    if (lastIndex < htmlContent.length) {
      final remainingContent = htmlContent.substring(lastIndex).trim();
      if (remainingContent.isNotEmpty) {
        widgets.add(
          HtmlWidget(
            remainingContent,
            textStyle: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.normal,
              height: 1.6,
              letterSpacing: 0.2,
            ),
          ),
        );
      }
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }
}

// Dotted Line Painter for separator
class DottedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const dashWidth = 5.0;
    const dashSpace = 3.0;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(startX + dashWidth, size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

