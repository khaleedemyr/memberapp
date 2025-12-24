import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import 'home_screen.dart';
import 'brands_screen.dart';
import 'rewards_screen.dart';
import 'whats_on_screen.dart';
import 'notifications_screen.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> with TickerProviderStateMixin {
  List<Map<String, dynamic>> _contactUs = [];
  bool _isLoading = true;
  
  int _selectedIndex = 2; // REWARD tab is selected
  int _unreadNotificationCount = 0;
  late AnimationController _rewardAnimationController;
  late Animation<double> _rewardBounceAnimation;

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
    _loadContactUs();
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

  Future<void> _loadContactUs() async {
    try {
      final data = await ApiService.getContactUs();
      setState(() {
        _contactUs = data;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading Contact Us: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _openWhatsApp(String? whatsappNumber) async {
    if (whatsappNumber == null || whatsappNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('WhatsApp number is not available'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Format nomor WhatsApp (pastikan tanpa + dan spasi)
    String phoneNumber = whatsappNumber.replaceAll(RegExp(r'[+\s]'), '');
    
    // Pastikan nomor dimulai dengan 62 (kode negara Indonesia)
    if (!phoneNumber.startsWith('62')) {
      // Jika dimulai dengan 0, ganti dengan 62
      if (phoneNumber.startsWith('0')) {
        phoneNumber = '62${phoneNumber.substring(1)}';
      } else {
        phoneNumber = '62$phoneNumber';
      }
    }

    final Uri whatsappUrl = Uri.parse('https://wa.me/$phoneNumber');
    
    try {
      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open WhatsApp'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Error opening WhatsApp: $e');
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
                                'CONTACT US',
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
                    : _contactUs.isEmpty
                        ? const Center(
                            child: Text(
                              'No contact information available',
                              style: TextStyle(color: Colors.white),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16.0),
                            itemCount: _contactUs.length,
                            itemBuilder: (context, index) {
                              final contact = _contactUs[index];
                              return _buildContactCard(contact);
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

  Widget _buildContactCard(Map<String, dynamic> contact) {
    const Color primaryYellow = Color(0xFFDBAB27);
    final hasWhatsApp = contact['whatsapp_number'] != null && 
                       contact['whatsapp_number'].toString().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryYellow.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.phone,
                color: Color(0xFFDBAB27),
                size: 24,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  contact['title'] ?? '',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          HtmlWidget(
            contact['content'] ?? '',
            textStyle: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              height: 1.5,
            ),
          ),
          if (hasWhatsApp) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openWhatsApp(contact['whatsapp_number']),
                icon: const Icon(Icons.chat, color: Colors.white),
                label: const Text(
                  'CHAT WITH US',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366), // WhatsApp green
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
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
}

