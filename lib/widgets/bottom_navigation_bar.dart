import 'package:flutter/material.dart';
import '../screens/notifications_screen.dart';
import '../screens/brands_screen.dart';
import '../screens/rewards_screen.dart';
import '../screens/whats_on_screen.dart';
import '../screens/home_screen.dart';
import '../services/notification_service.dart';
import '../l10n/app_localizations.dart';

class CustomBottomNavigationBar extends StatefulWidget {
  final int selectedIndex;
  final Function(int)? onItemTapped;

  const CustomBottomNavigationBar({
    super.key,
    this.selectedIndex = 2, // Default to REWARD
    this.onItemTapped,
  });

  @override
  State<CustomBottomNavigationBar> createState() => _CustomBottomNavigationBarState();
}

class _CustomBottomNavigationBarState extends State<CustomBottomNavigationBar> {
  int _unreadNotificationCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUnreadNotificationCount();
    
    // Periodically refresh unread count
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        _loadUnreadNotificationCount();
      }
    });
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

  void _handleItemTap(int index, BuildContext context) {
    if (widget.onItemTapped != null) {
      widget.onItemTapped!(index);
      return;
    }

    // Default navigation behavior
    if (index == 0) {
      // HOME - Navigate to home or do nothing if already on home
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else if (index == 1) {
      // BRAND
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const BrandsScreen()),
      );
    } else if (index == 2) {
      // REWARD
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const RewardsScreen()),
      );
    } else if (index == 3) {
      // WHAT'S ON
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => WhatsOnScreen()),
      );
    } else if (index == 4) {
      // NOTIFICATIONS
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const NotificationsScreen()),
      ).then((_) {
        // Refresh unread count when returning from notifications screen
        _loadUnreadNotificationCount();
      });
    }
  }

  Widget _buildBottomNavItem(IconData icon, String label, int index) {
    const Color primaryYellow = Color(0xFFFFD700);
    bool isSelected = widget.selectedIndex == index;
    bool isNotification = index == 4;

    return GestureDetector(
      onTap: () => _handleItemTap(index, context),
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
    bool isSelected = widget.selectedIndex == 2;

    return GestureDetector(
      onTap: () => _handleItemTap(2, context),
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

  @override
  Widget build(BuildContext context) {
    const Color primaryYellow = Color(0xFFFFD700);

    return SafeArea(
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
    );
  }
}

