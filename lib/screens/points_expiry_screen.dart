import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/point_earning.dart';
import 'home_screen.dart';
import 'brands_screen.dart';
import 'rewards_screen.dart';
import 'whats_on_screen.dart';

class PointsExpiryScreen extends StatefulWidget {
  const PointsExpiryScreen({super.key});

  @override
  State<PointsExpiryScreen> createState() => _PointsExpiryScreenState();
}

class _PointsExpiryScreenState extends State<PointsExpiryScreen> with TickerProviderStateMixin {
  int _selectedIndex = 2; // REWARD tab is selected
  late AnimationController _rewardAnimationController;
  late Animation<double> _rewardBounceAnimation;
  List<Map<String, dynamic>> _expiringPoints = [];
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
    _loadExpiringPoints();
  }

  @override
  void dispose() {
    _rewardAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadExpiringPoints() async {
    try {
      final token = await AuthService.getUserToken();
      if (token == null) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final expiringData = await ApiService.getPointsExpiringDetail(authToken: token);
      setState(() {
        _expiringPoints = expiringData;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading expiring points: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      final day = date.day;
      final month = months[date.month - 1];
      final year = date.year;
      return '$day $month $year';
    } catch (e) {
      return dateString;
    }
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
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: Stack(
                          children: [
                            // Back Button
                            Positioned(
                              left: 16,
                              top: 0,
                              bottom: 0,
                              child: Center(
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.arrow_back,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                ),
                              ),
                            ),
                            // Title
                            const Center(
                              child: Text(
                                'JUST-POINTS EXPIRY',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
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
              // Expiring Points List
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _expiringPoints.isEmpty
                        ? const Center(
                            child: Text(
                              'No points expiring soon',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: _expiringPoints.length,
                            itemBuilder: (context, index) {
                              return _buildExpiringPointItem(_expiringPoints[index]);
                            },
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

  Widget _buildExpiringPointItem(Map<String, dynamic> pointData) {
    const Color primaryYellow = Color(0xFFDBAB27);
    // Safe casting for remaining_points (handle int or double)
    final remainingPointsValue = pointData['remaining_points'];
    final remainingPoints = remainingPointsValue is int
        ? remainingPointsValue
        : (remainingPointsValue is double
            ? remainingPointsValue.toInt()
            : (remainingPointsValue is num ? remainingPointsValue.toInt() : 0));
    
    final expiresAt = pointData['expires_at'] as String;
    final earnedAt = pointData['earned_at'] as String?;
    final isExpired = pointData['is_expired'] == true || pointData['is_expired'] == 1;
    
    // Check if point is fully redeemed
    final isFullyRedeemedValue = pointData['is_fully_redeemed'];
    final isFullyRedeemed = isFullyRedeemedValue == true || isFullyRedeemedValue == 1 || remainingPoints == 0;
    
    // Safe casting for days_until_expiry (handle int or double)
    final daysUntilExpiryValue = pointData['days_until_expiry'];
    final daysUntilExpiry = daysUntilExpiryValue == null
        ? null
        : (daysUntilExpiryValue is int
            ? daysUntilExpiryValue
            : (daysUntilExpiryValue is double
                ? daysUntilExpiryValue.toInt()
                : (daysUntilExpiryValue is num ? daysUntilExpiryValue.toInt() : 0)));

    // Calculate days until expiry
    int daysLeft = 0;
    if (daysUntilExpiry != null) {
      daysLeft = daysUntilExpiry;
    } else if (!isExpired) {
      try {
        final expiryDate = DateTime.parse(expiresAt);
        final now = DateTime.now();
        daysLeft = expiryDate.difference(now).inDays;
      } catch (e) {
        daysLeft = 0;
      }
    }

    // Build Stack children list
    List<Widget> stackChildren = [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: isExpired ? Colors.grey[300] : (isFullyRedeemed ? Colors.grey[300] : primaryYellow),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                isExpired ? Icons.close : (isFullyRedeemed ? Icons.check_circle : Icons.access_time),
                color: isExpired ? Colors.grey[600] : (isFullyRedeemed ? Colors.grey[600] : Colors.white),
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Point Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_formatPoints(remainingPoints)} JUST-Points',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    decoration: (isExpired || isFullyRedeemed) ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                if (earnedAt != null)
                  Text(
                    'Earned: ${_formatDate(earnedAt)}',
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  isExpired
                      ? 'Expired on ${_formatDate(expiresAt)}'
                      : daysLeft == 0
                          ? 'Expires today'
                          : daysLeft == 1
                              ? 'Expires tomorrow (${_formatDate(expiresAt)})'
                              : 'Expires in $daysLeft days (${_formatDate(expiresAt)})',
                  style: TextStyle(
                    color: isExpired ? Colors.red : (daysLeft <= 7 ? Colors.orange : Colors.black87),
                    fontSize: 13,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ];

    // Add badge if expired
    if (isExpired) {
      stackChildren.add(
        Positioned(
          top: 12,
          right: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Text(
              'Expired',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      );
    } else if (isFullyRedeemed) {
      // Add badge if redeemed (but not expired)
      stackChildren.add(
        Positioned(
          top: 12,
          right: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.orange,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Text(
              'Redeemed',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Stack(
            children: stackChildren,
          ),
        ),
        // Dotted line separator
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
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

