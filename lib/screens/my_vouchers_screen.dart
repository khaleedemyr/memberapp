import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

// Widget untuk menampilkan list voucher (bisa digunakan di dalam screen lain)
class MyVouchersList extends StatefulWidget {
  const MyVouchersList({super.key});

  @override
  State<MyVouchersList> createState() => _MyVouchersListState();
}

class _MyVouchersListState extends State<MyVouchersList> {
  static const Color primaryYellow = Color(0xFFDBAB27);
  List<Map<String, dynamic>> vouchers = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;
  int _offset = 0;
  static const int _limit = 5;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadVouchers();
  }

  Future<void> _loadVouchers({bool loadMore = false}) async {
    try {
      final token = await AuthService.getUserToken();
      if (token == null) {
        setState(() {
          _isLoading = false;
          _error = 'Please login to view vouchers';
        });
        return;
      }

      // Calculate offset before API call
      final currentOffset = loadMore ? _offset : 0;

      if (loadMore) {
        setState(() {
          _isLoadingMore = true;
        });
      } else {
        setState(() {
          _isLoading = true;
          _offset = 0;
          vouchers = [];
          _hasMore = true; // Reset hasMore when loading fresh
        });
      }

      print('Loading vouchers with token: ${token.substring(0, 20)}... (offset: $currentOffset, limit: $_limit, loadMore: $loadMore)');
      final result = await ApiService.getVouchers(
        authToken: token,
        limit: _limit,
        offset: currentOffset,
      );
      
      final vouchersData = result['vouchers'] as List<Map<String, dynamic>>;
      final pagination = result['pagination'] as Map<String, dynamic>;
      
      print('Vouchers loaded: ${vouchersData.length} items');
      print('Pagination: $pagination');
      print('Current offset before update: $_offset');
      
      setState(() {
        if (loadMore) {
          // Filter out duplicates by checking if voucher already exists
          final existingIds = vouchers.map((v) => v['id']).toSet();
          final uniqueNewVouchers = vouchersData.where((v) => !existingIds.contains(v['id'])).toList();
          print('My Voucher - Unique new items (after filtering duplicates): ${uniqueNewVouchers.length}');
          vouchers.addAll(uniqueNewVouchers);
        } else {
          vouchers = vouchersData;
        }
        _offset = vouchers.length; // Update offset to current list length
        _hasMore = pagination['has_more'] ?? false;
        _isLoading = false;
        _isLoadingMore = false;
        _error = null;
        print('After update - offset: $_offset, hasMore: $_hasMore, total vouchers: ${vouchers.length}');
        print('My Voucher - Will show Load More button: $_hasMore && !$_isLoadingMore');
      });
    } catch (e) {
      print('Error loading vouchers: $e');
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        _error = 'Failed to load vouchers: ${e.toString()}';
      });
    }
  }

  Future<void> _loadMore() async {
    if (!_isLoadingMore && _hasMore) {
      await _loadVouchers(loadMore: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _error!,
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadVouchers,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (vouchers.isEmpty && !_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'No vouchers available',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    print('My Voucher - Building widget: vouchers=${vouchers.length}, hasMore=$_hasMore, isLoadingMore=$_isLoadingMore, isLoading=$_isLoading');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          itemCount: vouchers.length,
          itemBuilder: (context, index) {
            if (index >= vouchers.length) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: _buildVoucherImage(vouchers[index]),
            );
          },
        ),
        // Load More Button
        if (_hasMore && !_isLoadingMore && !_isLoading)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loadMore,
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
          ),
        if (_isLoadingMore)
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFDBAB27)),
            ),
          ),
      ],
    );
  }

  Widget _buildVoucherImage(Map<String, dynamic> voucher) {
    const Color primaryYellow = Color(0xFFDBAB27);
    final bool isRedeemed = voucher['status'] == 'used';
    final bool isExpired = voucher['is_expired'] == true;

    return GestureDetector(
      onTap: () {
        _showVoucherDetail(context, voucher);
      },
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            height: 200, // Fixed height untuk full width image
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: voucher['image'] != null && voucher['image'].toString().isNotEmpty
                  ? Image.network(
                      voucher['image'],
                      fit: BoxFit.cover, // Stretch image to fill container
                      width: double.infinity,
                      height: 200,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          width: double.infinity,
                          height: 200,
                          color: Colors.grey[300],
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                              valueColor: const AlwaysStoppedAnimation<Color>(primaryYellow),
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: double.infinity,
                          height: 200,
                          color: Colors.grey[300],
                          child: const Center(
                            child: Icon(
                              Icons.image,
                              color: Colors.grey,
                              size: 40,
                            ),
                          ),
                        );
                      },
                    )
                  : Container(
                      width: double.infinity,
                      height: 200,
                      color: Colors.grey[300],
                      child: const Center(
                        child: Icon(
                          Icons.image,
                          color: Colors.grey,
                          size: 40,
                        ),
                      ),
                    ),
            ),
          ),
          // Expired badge (show first if both expired and redeemed)
          if (isExpired)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cancel,
                      color: Colors.white,
                      size: 16,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Expired',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            )
          // Redeemed badge (only if not expired)
          else if (isRedeemed)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: Colors.white,
                      size: 16,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Redeemed',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showVoucherDetail(BuildContext context, Map<String, dynamic> voucher) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VoucherDetailModal(voucher: voucher),
    );
  }
}

// Modal untuk menampilkan detail voucher
class VoucherDetailModal extends StatelessWidget {
  final Map<String, dynamic> voucher;

  const VoucherDetailModal({super.key, required this.voucher});

  String _formatExpireDate(String dateString) {
    try {
      final dateTime = DateTime.parse(dateString);
      final months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 
                     'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
      final day = dateTime.day.toString().padLeft(2, '0');
      final month = months[dateTime.month - 1];
      final year = dateTime.year;
      final hour = dateTime.hour.toString().padLeft(2, '0');
      final minute = dateTime.minute.toString().padLeft(2, '0');
      return '$day $month $year, $hour:$minute';
    } catch (e) {
      return dateString; // Return original string if parsing fails
    }
  }

  String _formatDate(String dateString) {
    try {
      // Backend now returns 'Y-m-d H:i:s' format (local time, no timezone)
      // Parse it directly as local time
      DateTime dateTime;
      
      // Check format: if it's 'Y-m-d H:i:s' (19 chars, no timezone), parse as local
      if (dateString.length == 19 && !dateString.contains('T') && !dateString.contains('Z')) {
        // Format: '2025-11-29 10:00:16' - parse as local time
        final parts = dateString.split(' ');
        final dateParts = parts[0].split('-');
        final timeParts = parts[1].split(':');
        dateTime = DateTime(
          int.parse(dateParts[0]), // year
          int.parse(dateParts[1]), // month
          int.parse(dateParts[2]), // day
          int.parse(timeParts[0]), // hour
          int.parse(timeParts[1]), // minute
          timeParts.length > 2 ? int.parse(timeParts[2]) : 0, // second
        );
      } else {
        // ISO8601 format with timezone - parse and convert to local
        dateTime = DateTime.parse(dateString);
        if (dateTime.isUtc) {
          dateTime = dateTime.toLocal();
        }
      }
      
      final months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 
                     'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
      final day = dateTime.day.toString().padLeft(2, '0');
      final month = months[dateTime.month - 1];
      final year = dateTime.year;
      final hour = dateTime.hour.toString().padLeft(2, '0');
      final minute = dateTime.minute.toString().padLeft(2, '0');
      
      return '$day $month $year, $hour:$minute';
    } catch (e) {
      print('Error formatting date: $dateString, error: $e');
      return dateString; // Return original string if parsing fails
    }
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Colors.green,
          size: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                  fontWeight: FontWeight.normal,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryYellow = Color(0xFFDBAB27);

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Close button
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          // Voucher Detail Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    // Perforated edges (dotted lines di kiri dan kanan)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: CustomPaint(
                        painter: PerforatedEdgePainter(isLeft: true),
                        size: const Size(20, double.infinity),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: CustomPaint(
                        painter: PerforatedEdgePainter(isLeft: false),
                        size: const Size(20, double.infinity),
                      ),
                    ),
                    // Content
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Brand Name
                          Text(
                            (voucher['brand'] ?? 'JUSTUS GROUP').toString().toUpperCase(),
                            style: const TextStyle(
                              color: primaryYellow,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          // Subtitle
                          if (voucher['subtitle'] != null && voucher['subtitle'].toString().isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              voucher['subtitle'].toString().toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.normal,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          // Discount, Value, Free Item, or Cashback
                          if (voucher['type'] == 'discount' && voucher['discount'] != null)
                            Text(
                              voucher['discount'].toString().toUpperCase(),
                              style: const TextStyle(
                                color: primaryYellow,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          if (voucher['type'] == 'value' && voucher['value'] != null)
                            Text(
                              voucher['value'].toString(),
                              style: const TextStyle(
                                color: primaryYellow,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          if (voucher['type'] == 'free' && voucher['free'] != null) ...[
                            Text(
                              voucher['free'].toString().toUpperCase(),
                              style: const TextStyle(
                                color: primaryYellow,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            // Show free item selection info if available
                            if (voucher['free_item_selection'] != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                voucher['free_item_selection'] == 'single' 
                                  ? 'Pilih salah satu item' 
                                  : 'Semua item gratis',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.normal,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                          if (voucher['type'] == 'cashback' && voucher['cashback'] != null)
                            Text(
                              voucher['cashback'].toString().toUpperCase(),
                              style: const TextStyle(
                                color: primaryYellow,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          const SizedBox(height: 16),
                          // Free Item Details (if multiple items)
                          if (voucher['type'] == 'free' && voucher['free_item_details'] != null && (voucher['free_item_details'] as List).isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.all(12.0),
                              decoration: BoxDecoration(
                                color: primaryYellow.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: primaryYellow.withOpacity(0.3)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.card_giftcard,
                                        color: primaryYellow,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        voucher['free_item_selection'] == 'single' 
                                          ? 'Pilih Salah Satu Item Gratis:' 
                                          : 'Semua Item Gratis:',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: primaryYellow,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ...((voucher['free_item_details'] as List).map((item) {
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 4.0),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.check_circle,
                                            color: primaryYellow,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              item['name'] ?? 'Item ID: ${item['id']}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Colors.white,
                                                fontWeight: FontWeight.normal,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList()),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          // Description
                          if (voucher['description'] != null && voucher['description'].toString().isNotEmpty)
                            Text(
                              voucher['description'].toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.normal,
                                letterSpacing: 0.3,
                                height: 1.5,
                              ),
                            ),
                          // Min Transaction (untuk value voucher)
                          if (voucher['minTransaction'] != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              voucher['minTransaction'].toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ],
                          // Max Discount
                          if (voucher['maxDiscount'] != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Maximum Discount: Rp ${voucher['maxDiscount']}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ],
                          if (voucher['note'] != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              voucher['note'].toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          // Applicable Time
                          if (voucher['applicableTime'] != null && voucher['applicableTime'].toString().isNotEmpty) ...[
                            Text(
                              'Applicable Time: ${voucher['applicableTime']}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.normal,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          // Valid Date (Days)
                          if (voucher['validDate'] != null)
                            Text(
                              voucher['validDate'].toString(),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                                fontWeight: FontWeight.normal,
                                letterSpacing: 0.2,
                              ),
                            ),
                          const SizedBox(height: 24),
                          // Expired Information (for expired vouchers)
                          if (voucher['is_expired'] == true) ...[
                            Container(
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.red.withOpacity(0.3)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.cancel,
                                        color: Colors.red,
                                        size: 24,
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Voucher Telah Expired',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  if (voucher['expires_at'] != null) ...[
                                    _buildInfoRow(
                                      Icons.access_time,
                                      'Tanggal Expire',
                                      _formatDate(voucher['expires_at'].toString()),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                          // Redemption Information (for used vouchers)
                          if (voucher['status'] == 'used') ...[
                            Container(
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.green.withOpacity(0.3)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 24,
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Voucher Telah Di-redeem',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  if (voucher['used_at'] != null) ...[
                                    _buildInfoRow(
                                      Icons.access_time,
                                      'Tanggal Redeem',
                                      _formatDate(voucher['used_at'].toString()),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  if (voucher['used_in_outlet_name'] != null) ...[
                                    _buildInfoRow(
                                      Icons.store,
                                      'Outlet',
                                      voucher['used_in_outlet_name'].toString(),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  if (voucher['used_in_transaction_id'] != null) ...[
                                    _buildInfoRow(
                                      Icons.receipt,
                                      'Transaksi',
                                      voucher['used_in_transaction_id'].toString(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                          // QR Code and Serial Code Section (only for active and non-expired vouchers)
                          if (voucher['status'] != 'used' && voucher['is_expired'] != true && voucher['serial_code'] != null && voucher['serial_code'].toString().isNotEmpty) ...[
                            // QR Code
                            Container(
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: QrImageView(
                                data: voucher['serial_code'].toString(),
                                version: QrVersions.auto,
                                size: 200.0,
                                backgroundColor: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Serial Code Text
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.white.withOpacity(0.3)),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'SERIAL CODE',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white70,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    voucher['serial_code'].toString(),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          // Expire Information
                          if (voucher['expires_at'] != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12.0),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.access_time,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Expires: ${_formatExpireDate(voucher['expires_at'].toString())}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          // Outlet Information
                          Container(
                            padding: const EdgeInsets.all(12.0),
                            decoration: BoxDecoration(
                              color: primaryYellow.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: primaryYellow.withOpacity(0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.store,
                                      color: primaryYellow,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Bisa Ditukar Di:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: primaryYellow,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                if (voucher['all_outlets'] == true || (voucher['outlets'] == null || (voucher['outlets'] as List).isEmpty)) ...[
                                  const Text(
                                    'Semua Outlet',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white,
                                      fontWeight: FontWeight.normal,
                                    ),
                                  ),
                                ] else ...[
                                  ...((voucher['outlets'] as List?) ?? []).map((outlet) {
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 4.0),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Icon(
                                            Icons.location_on,
                                            color: primaryYellow,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  outlet['name'] ?? 'Unknown Outlet',
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                if (outlet['address'] != null && outlet['address'].toString().isNotEmpty)
                                                  Text(
                                                    outlet['address'].toString(),
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      color: Colors.white70,
                                                      fontWeight: FontWeight.normal,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          // JUST - VOUCHER label
                          Text(
                            'JUST - VOUCHER',
                            style: const TextStyle(
                              color: primaryYellow,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Painter untuk perforated edge (tampilan seperti tiket)
class PerforatedEdgePainter extends CustomPainter {
  final bool isLeft;

  PerforatedEdgePainter({required this.isLeft});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    const double circleRadius = 5;
    const double spacing = 10;
    double startY = circleRadius;

    // Gambar semi-circle (setengah lingkaran) di sisi kiri atau kanan
    while (startY < size.height - circleRadius) {
      final Offset center = Offset(
        isLeft ? 0 : size.width,
        startY,
      );
      
      // Gambar setengah lingkaran yang menghadap ke dalam
      final Rect rect = Rect.fromCircle(center: center, radius: circleRadius);
      canvas.drawArc(
        rect,
        isLeft ? 0 : 3.14159, // 0 = kanan, pi = kiri
        3.14159, // 180 derajat
        false,
        paint,
      );
      
      startY += spacing;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

