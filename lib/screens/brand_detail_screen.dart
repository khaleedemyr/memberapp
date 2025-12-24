import 'package:flutter/material.dart';
import '../widgets/image_lightbox.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/brand.dart' as brand_model;
import '../services/api_service.dart';
import '../services/notification_service.dart';
import '../l10n/app_localizations.dart';
import 'home_screen.dart';
import 'brand_map_screen.dart';
import 'brands_screen.dart';
import 'rewards_screen.dart';
import 'whats_on_screen.dart';
import 'notifications_screen.dart';
import 'brand_pdf_viewer_screen.dart';
import 'brand_gallery_screen.dart';
import 'brand_facility_screen.dart';

class BrandDetailScreen extends StatefulWidget {
  final brand_model.Brand brand;

  const BrandDetailScreen({
    super.key,
    required this.brand,
  });

  @override
  State<BrandDetailScreen> createState() => _BrandDetailScreenState();
}

class _BrandDetailScreenState extends State<BrandDetailScreen> with TickerProviderStateMixin {
  int _selectedIndex = 1; // BRAND tab is selected
  int _unreadNotificationCount = 0;
  late AnimationController _rewardAnimationController;
  late Animation<double> _rewardBounceAnimation;
  brand_model.Brand? _brandData;
  bool _isLoading = true;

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
    _loadBrandDetail();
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

  Future<void> _loadBrandDetail() async {
    try {
      final brandDetail = await ApiService.getBrandDetail(widget.brand.id);
      if (brandDetail != null) {
        print('Brand detail loaded - facility: ${brandDetail['facility']}');
        print('Brand detail loaded - facility type: ${brandDetail['facility'].runtimeType}');
        print('Brand detail loaded - facility length: ${brandDetail['facility'] is List ? (brandDetail['facility'] as List).length : 'not a list'}');
        print('Brand detail loaded - gallery: ${brandDetail['gallery']}');
        print('Brand detail loaded - gallery type: ${brandDetail['gallery'].runtimeType}');
        print('Brand detail loaded - gallery length: ${brandDetail['gallery'] is List ? (brandDetail['gallery'] as List).length : 'not a list'}');
        if (brandDetail['gallery'] is List) {
          print('Brand detail gallery items: ${(brandDetail['gallery'] as List).map((e) => e.toString()).join(', ')}');
        }
        try {
          setState(() {
            _brandData = brand_model.Brand.fromJson(brandDetail);
            print('Brand data facility: ${_brandData?.facility}');
            print('Brand data facility length: ${_brandData?.facility?.length ?? 0}');
            print('Brand data gallery: ${_brandData?.gallery}');
            print('Brand data gallery length: ${_brandData?.gallery?.length ?? 0}');
            if (_brandData?.gallery != null) {
              print('Brand data gallery items: ${_brandData!.gallery!.map((e) => e.toString()).join(', ')}');
            }
            _isLoading = false;
          });
        } catch (parseError) {
          print('Error parsing brand data: $parseError');
          print('Brand detail JSON: $brandDetail');
          setState(() {
            _brandData = widget.brand; // Fallback to initial brand data
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _brandData = widget.brand; // Fallback to initial brand data
          _isLoading = false;
        });
      }
    } catch (e, stackTrace) {
      print('Error loading brand detail: $e');
      print('Stack trace: $stackTrace');
      setState(() {
        _brandData = widget.brand; // Fallback to initial brand data
        _isLoading = false;
      });
    }
  }

  Future<void> _openWhatsApp() async {
    // Use _brandData if available, otherwise fallback to widget.brand
    final whatsappNumber = _brandData?.whatsappNumber ?? widget.brand.whatsappNumber;
    
    if (whatsappNumber == null || whatsappNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('WhatsApp number is not available for this outlet'),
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
  void dispose() {
    _rewardAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryYellow = Color(0xFFDBAB27); // Fine Gold

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: false,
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
                // Back Button
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                // Title
                const Expanded(
                  child: Text(
                    'BRAND',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                // Spacer untuk balance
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
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Brand Info Section
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Logo (Clickable)
                      GestureDetector(
                        onTap: () {
                          final logoUrl = _brandData?.logo ?? widget.brand.logo;
                          if (logoUrl != null && logoUrl.isNotEmpty) {
                            ImageLightbox.show(
                              context,
                              logoUrl,
                              title: widget.brand.name,
                            );
                          }
                        },
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                            border: Border.all(color: primaryYellow, width: 2),
                          ),
                          child: Center(
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFDBAB27)),
                                  )
                                : (_brandData?.logo != null && _brandData!.logo!.isNotEmpty)
                                    ? ClipOval(
                                        child: CachedNetworkImage(
                                          imageUrl: _brandData!.logo!,
                                          fit: BoxFit.cover,
                                          width: 80,
                                          height: 80,
                                          placeholder: (context, url) => Container(
                                            width: 80,
                                            height: 80,
                                            color: Colors.grey[200],
                                            child: const Center(
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFDBAB27)),
                                              ),
                                            ),
                                          ),
                                          errorWidget: (context, url, error) => _buildDefaultLogo(),
                                        ),
                                      )
                                    : _buildDefaultLogo(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Brand Name and Location
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.brand.name.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            if (widget.brand.address != null && widget.brand.address!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                widget.brand.address!.toUpperCase(),
                                style: TextStyle(
                                  color: primaryYellow,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Dotted Line Separator
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0),
                  height: 1,
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Colors.grey[300]!,
                        width: 1,
                        style: BorderStyle.solid,
                      ),
                    ),
                  ),
                  child: CustomPaint(
                    painter: DottedLinePainter(),
                    size: const Size(double.infinity, 1),
                  ),
                ),
                const SizedBox(height: 24),
                // Action Buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      _buildActionButton(
                        'MENU',
                        Icons.restaurant_menu,
                        () {
                          if (_brandData?.pdfMenu != null && _brandData!.pdfMenu!.isNotEmpty) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BrandPdfViewerScreen(
                                  pdfUrl: _brandData!.pdfMenu!,
                                  title: '${_brandData!.name} - Menu',
                                ),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Menu PDF is not available'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        enabled: _brandData?.pdfMenu != null && _brandData!.pdfMenu!.isNotEmpty,
                      ),
                      const SizedBox(height: 12),
                      _buildActionButton(
                        AppLocalizations.of(context)?.monthlyPromotion ?? 'MONTHLY PROMOTION',
                        Icons.local_dining,
                        () {
                          if (_brandData?.pdfNewDiningExperience != null &&
                              _brandData!.pdfNewDiningExperience!.isNotEmpty) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BrandPdfViewerScreen(
                                  pdfUrl: _brandData!.pdfNewDiningExperience!,
                                  title: '${_brandData!.name} - ${AppLocalizations.of(context)?.monthlyPromotion ?? 'MONTHLY PROMOTION'}',
                                ),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(AppLocalizations.of(context)?.monthlyPromotionPdfNotAvailable ?? 'Monthly Promotion PDF is not available'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        enabled: _brandData?.pdfNewDiningExperience != null &&
                            _brandData!.pdfNewDiningExperience!.isNotEmpty,
                      ),
                      const SizedBox(height: 12),
                      _buildActionButton(
                        'OUTLET GALERY',
                        Icons.photo_library,
                        () {
                          // Use _brandData if available, otherwise fallback to widget.brand
                          final galleryData = _brandData?.gallery ?? widget.brand.gallery;
                          if (galleryData != null && galleryData.isNotEmpty) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BrandGalleryScreen(
                                  galleryImages: galleryData,
                                  brandName: _brandData?.name ?? widget.brand.name,
                                ),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Gallery is not available'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        enabled: true, // Always enable button, check inside onTap
                      ),
                      const SizedBox(height: 12),
                      _buildActionButton(
                        'FACILITY',
                        Icons.business_center,
                        () {
                          print('FACILITY button clicked');
                          print('_brandData?.facility: ${_brandData?.facility}');
                          print('_brandData?.facility length: ${_brandData?.facility?.length ?? 0}');
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BrandFacilityScreen(
                                facilities: _brandData?.facility ?? [],
                                brandName: _brandData?.name ?? widget.brand.name,
                              ),
                            ),
                          );
                        },
                        enabled: true,
                      ),
                      const SizedBox(height: 12),
                      if (_brandData?.tripadvisorLink != null && _brandData!.tripadvisorLink!.isNotEmpty)
                        _buildActionButton(
                          'GOOGLE REVIEW',
                          Icons.star,
                          () async {
                            try {
                              String urlString = _brandData!.tripadvisorLink!.trim();
                              
                              // Ensure URL has protocol
                              if (!urlString.startsWith('http://') && !urlString.startsWith('https://')) {
                                urlString = 'https://$urlString';
                              }
                              
                              print('Attempting to open TripAdvisor URL: $urlString');
                              
                              final url = Uri.parse(urlString);
                              
                              // Validate URL
                              if (!url.hasScheme || (!url.scheme.startsWith('http'))) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Invalid URL format. Please check the TripAdvisor link.'),
                                      backgroundColor: Colors.red,
                                      duration: Duration(seconds: 3),
                                    ),
                                  );
                                }
                                return;
                              }
                              
                              // Try multiple launch modes without canLaunchUrl check
                              bool launched = false;
                              
                              // First try: platform default (most reliable)
                              try {
                                launched = await launchUrl(
                                  url,
                                  mode: LaunchMode.platformDefault,
                                );
                                print('LaunchMode.platformDefault result: $launched');
                                if (launched) return; // Success, exit early
                              } catch (e) {
                                print('LaunchMode.platformDefault failed: $e');
                              }
                              
                              // Fallback: external application
                              if (!launched) {
                                try {
                                  launched = await launchUrl(
                                    url,
                                    mode: LaunchMode.externalApplication,
                                  );
                                  print('LaunchMode.externalApplication result: $launched');
                                  if (launched) return; // Success, exit early
                                } catch (e) {
                                  print('LaunchMode.externalApplication failed: $e');
                                }
                              }
                              
                              // Last fallback: inAppWebView (if available)
                              if (!launched) {
                                try {
                                  launched = await launchUrl(
                                    url,
                                    mode: LaunchMode.inAppWebView,
                                  );
                                  print('LaunchMode.inAppWebView result: $launched');
                                  if (launched) return; // Success, exit early
                                } catch (e) {
                                  print('LaunchMode.inAppWebView failed: $e');
                                }
                              }
                              
                              if (!launched && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Could not open TripAdvisor link. Please check if the URL is valid or try again later.'),
                                    backgroundColor: Colors.red,
                                    duration: Duration(seconds: 3),
                                  ),
                                );
                              }
                            } catch (e) {
                              print('Error opening TripAdvisor link: $e');
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Error: ${e.toString()}'),
                                    backgroundColor: Colors.red,
                                    duration: const Duration(seconds: 3),
                                  ),
                                );
                              }
                            }
                          },
                          enabled: true,
                        ),
                      if (_brandData?.tripadvisorLink != null && _brandData!.tripadvisorLink!.isNotEmpty)
                        const SizedBox(height: 12),
                      _buildActionButton('MAP', Icons.map, () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BrandMapScreen(brand: widget.brand),
                          ),
                        );
                      }),
                      const SizedBox(height: 12),
                      _buildActionButton(
                        'CHAT OUTLET',
                        Icons.chat,
                        () {
                          _openWhatsApp();
                        },
                        enabled: (_brandData?.whatsappNumber != null && _brandData!.whatsappNumber!.isNotEmpty) ||
                                 (widget.brand.whatsappNumber != null && widget.brand.whatsappNumber!.isNotEmpty),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 80), // Space for bottom nav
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

  Widget _buildDefaultLogo() {
    const Color primaryYellow = Color(0xFFDBAB27);
    return Center(
      child: RichText(
        textAlign: TextAlign.center,
        text: const TextSpan(
          children: [
            TextSpan(
              text: 'Justus',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: primaryYellow,
                fontStyle: FontStyle.italic,
              ),
            ),
            TextSpan(
              text: '\n',
              style: TextStyle(height: 1.0),
            ),
            TextSpan(
              text: 'STEAK HOUSE',
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.normal,
                color: primaryYellow,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, VoidCallback onTap, {bool enabled = true}) {
    const Color primaryYellow = Color(0xFFDBAB27);

    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: primaryYellow.withOpacity(0.6),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (label == 'CHAT OUTLET')
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: Icon(
                    Icons.chat_bubble_outline,
                    color: primaryYellow,
                    size: 20,
                  ),
                ),
              Text(
                label,
                style: TextStyle(
                  color: primaryYellow,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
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
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else if (index == 1) {
          // Navigate to BRAND
          Navigator.pushReplacement(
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
                const SizedBox(height: 8),
                // REWARD label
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

// Custom Painter for Dotted Line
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

