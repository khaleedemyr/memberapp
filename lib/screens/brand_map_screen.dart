import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/brand.dart' as brand_model;
import '../services/notification_service.dart';
import 'home_screen.dart';
import 'brands_screen.dart';
import 'rewards_screen.dart';
import 'whats_on_screen.dart';
import 'notifications_screen.dart';

class BrandMapScreen extends StatefulWidget {
  final brand_model.Brand brand;

  const BrandMapScreen({
    super.key,
    required this.brand,
  });

  @override
  State<BrandMapScreen> createState() => _BrandMapScreenState();
}

class _BrandMapScreenState extends State<BrandMapScreen> with TickerProviderStateMixin {
  GoogleMapController? _mapController;
  LatLng? _location;
  int _selectedIndex = 1; // BRAND tab is selected
  int _unreadNotificationCount = 0;
  late AnimationController _rewardAnimationController;
  late Animation<double> _rewardBounceAnimation;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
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

  void _initializeLocation() {
    if (widget.brand.lat != null && widget.brand.long != null) {
      final double? lat = double.tryParse(widget.brand.lat!);
      final double? lng = double.tryParse(widget.brand.long!);
      if (lat != null && lng != null && lat != 0.0 && lng != 0.0) {
        setState(() {
          _location = LatLng(lat, lng);
        });
      } else {
        print('Invalid coordinates: lat=$lat, lng=$lng');
      }
    } else {
      print('Missing coordinates: lat=${widget.brand.lat}, long=${widget.brand.long}');
    }
  }
  
  String _getGoogleMapsEmbedHtml() {
    if (widget.brand.lat != null && widget.brand.long != null) {
      final double? lat = double.tryParse(widget.brand.lat!);
      final double? lng = double.tryParse(widget.brand.long!);
      if (lat != null && lng != null && lat != 0.0 && lng != 0.0) {
        // Menggunakan HTML iframe untuk Google Maps embed
        return '''
<!DOCTYPE html>
<html>
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=no">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        html, body { width: 100%; height: 100%; overflow: hidden; }
        iframe { 
            width: 100%; 
            height: 100%; 
            border: 0; 
            position: absolute;
            top: 0;
            left: 0;
        }
    </style>
</head>
<body>
    <iframe
        src="https://www.google.com/maps?q=$lat,$lng&hl=en&z=15&output=embed"
        frameborder="0"
        style="border:0"
        allowfullscreen>
    </iframe>
</body>
</html>
        ''';
      }
    }
    return '';
  }
  
  String _getGoogleMapsStaticImageUrl() {
    if (widget.brand.lat != null && widget.brand.long != null) {
      final double? lat = double.tryParse(widget.brand.lat!);
      final double? lng = double.tryParse(widget.brand.long!);
      if (lat != null && lng != null && lat != 0.0 && lng != 0.0) {
        // Menggunakan Google Maps Static Image API (tidak perlu API key untuk basic usage)
        return 'https://maps.googleapis.com/maps/api/staticmap?center=$lat,$lng&zoom=15&size=600x400&markers=color:red|$lat,$lng&key=';
      }
    }
    return '';
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _rewardAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryYellow = Color(0xFFDBAB27); // Fine Gold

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
                // Back Button
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                // Title
                const Expanded(
                  child: Text(
                    'MAP',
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
                const SizedBox(width: 48),
              ],
            ),
            ),
          ],
        ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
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
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Brand Info Card
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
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
                                children: [
                                  // Brand Name
                                  Text(
                                    widget.brand.name.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  if (widget.brand.address != null && widget.brand.address!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(Icons.location_on, color: primaryYellow, size: 20),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            widget.brand.address!,
                                            style: const TextStyle(
                                              color: Colors.black87,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  if (widget.brand.lat != null && widget.brand.long != null) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(Icons.map, color: primaryYellow, size: 20),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${widget.brand.lat}, ${widget.brand.long}',
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            // Google Maps with button directly below
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: MediaQuery.of(context).size.height * 0.5, // Use MediaQuery for more accurate height
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.grey[300]!),
                                    color: Colors.white,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: _getGoogleMapsEmbedHtml().isNotEmpty
                                        ? SizedBox.expand(
                                            child: WebViewWidget(
                                              controller: WebViewController()
                                                ..setJavaScriptMode(JavaScriptMode.unrestricted)
                                                ..setBackgroundColor(Colors.transparent)
                                                ..loadHtmlString(_getGoogleMapsEmbedHtml()),
                                            ),
                                          )
                                        : _location != null
                                            ? GoogleMap(
                                                initialCameraPosition: CameraPosition(
                                                  target: _location!,
                                                  zoom: 15.0,
                                                ),
                                                markers: {
                                                  Marker(
                                                    markerId: const MarkerId('brand_location'),
                                                    position: _location!,
                                                    infoWindow: InfoWindow(
                                                      title: widget.brand.name,
                                                      snippet: widget.brand.address ?? '',
                                                    ),
                                                  ),
                                                },
                                                onMapCreated: (GoogleMapController controller) {
                                                  _mapController = controller;
                                                },
                                                myLocationButtonEnabled: true,
                                                myLocationEnabled: true,
                                                zoomControlsEnabled: true,
                                              )
                                            : Container(
                                                color: Colors.grey[200],
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons.map,
                                                      size: 60,
                                                      color: Colors.grey[400],
                                                    ),
                                                    const SizedBox(height: 16),
                                                    Text(
                                                      'Location not available',
                                                      style: TextStyle(
                                                        color: Colors.grey[600],
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                    if (widget.brand.lat != null || widget.brand.long != null) ...[
                                                      const SizedBox(height: 8),
                                                      Text(
                                                        'Lat: ${widget.brand.lat ?? "N/A"}, Long: ${widget.brand.long ?? "N/A"}',
                                                        style: TextStyle(
                                                          color: Colors.grey[500],
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                  ),
                                ),
                                // Open in Google Maps Button - directly below map
                                if (widget.brand.lat != null && widget.brand.long != null) ...[
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () => _openGoogleMaps(),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: primaryYellow,
                                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.directions,
                                            color: Colors.black,
                                            size: 24,
                                          ),
                                          const SizedBox(width: 8),
                                          const Text(
                                            'OPEN IN GOOGLE MAPS',
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                                if (widget.brand.url_places != null && widget.brand.url_places!.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () => _openGoogleMapsUrl(),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          side: BorderSide(color: primaryYellow, width: 2),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.open_in_new,
                                            color: primaryYellow,
                                            size: 24,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'VIEW ON GOOGLE PLACES',
                                            style: TextStyle(
                                              color: primaryYellow,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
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
                  'assets/images/headernew.jpg',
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

  Future<void> _openGoogleMaps() async {
    if (widget.brand.lat == null || widget.brand.long == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location coordinates not available'),
        ),
      );
      return;
    }

    final double lat = double.tryParse(widget.brand.lat!) ?? 0.0;
    final double lng = double.tryParse(widget.brand.long!) ?? 0.0;

    // Google Maps URL untuk direction
    final String googleMapsUrl = 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng';
    
    // Atau untuk langsung ke lokasi
    // final String googleMapsUrl = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

    try {
      final Uri url = Uri.parse(googleMapsUrl);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open Google Maps'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
          ),
        );
      }
    }
  }

  Future<void> _openGoogleMapsUrl() async {
    if (widget.brand.url_places == null || widget.brand.url_places!.isEmpty) {
      return;
    }

    try {
      final Uri url = Uri.parse(widget.brand.url_places!);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open URL'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
          ),
        );
      }
    }
  }
}

