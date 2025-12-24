import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class VoucherStoreList extends StatefulWidget {
  const VoucherStoreList({super.key});

  @override
  State<VoucherStoreList> createState() => _VoucherStoreListState();
}

class _VoucherStoreListState extends State<VoucherStoreList> {
  List<Map<String, dynamic>> vouchers = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;
  int _offset = 0;
  static const int _limit = 10;
  bool _hasMore = true;
  int _memberPoints = 0;
  bool _isPurchasing = false;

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
          _error = 'Please login to view voucher store';
        });
        return;
      }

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
          _hasMore = true;
        });
      }

      final result = await ApiService.getVoucherStore(
        authToken: token,
        limit: _limit,
        offset: currentOffset,
      );
      
      final vouchersData = result['vouchers'] as List<Map<String, dynamic>>;
      final pagination = result['pagination'] as Map<String, dynamic>;
      final memberPoints = result['member_points'] as int? ?? 0;
      
      setState(() {
        if (loadMore) {
          final existingIds = vouchers.map((v) => v['id']).toSet();
          final uniqueNewVouchers = vouchersData.where((v) => !existingIds.contains(v['id'])).toList();
          vouchers.addAll(uniqueNewVouchers);
        } else {
          vouchers = vouchersData;
        }
        _offset = vouchers.length;
        _hasMore = pagination['has_more'] ?? false;
        _memberPoints = memberPoints;
        _isLoading = false;
        _isLoadingMore = false;
        _error = null;
      });
    } catch (e) {
      print('Error loading voucher store: $e');
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        _error = 'Failed to load voucher store: ${e.toString()}';
      });
    }
  }

  Future<void> _loadMore() async {
    if (!_isLoadingMore && _hasMore) {
      await _loadVouchers(loadMore: true);
    }
  }

  Future<void> _purchaseVoucher(Map<String, dynamic> voucher) async {
    if (_isPurchasing) return;

    final token = await AuthService.getUserToken();
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to purchase voucher')),
      );
      return;
    }

    // Confirm purchase
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Purchase Voucher'),
        content: Text(
          'Are you sure you want to purchase "${voucher['name']}" for ${voucher['points_required']} points?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDBAB27),
              foregroundColor: Colors.white,
            ),
            child: const Text('Purchase'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isPurchasing = true;
    });

    try {
      final result = await ApiService.purchaseVoucher(
        authToken: token,
        voucherId: voucher['id'] as int,
      );

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Voucher berhasil dibeli'),
            backgroundColor: Colors.green,
          ),
        );
        // Refresh vouchers to update has_voucher status
        await _loadVouchers();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to purchase voucher'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isPurchasing = false;
      });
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
            'No vouchers available in store',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Member Points Display removed - already shown in header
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
              child: _buildVoucherCard(vouchers[index]),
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
                  foregroundColor: const Color(0xFFDBAB27), // Changed to yellow text
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: const Color(0xFFDBAB27).withOpacity(0.6), width: 2), // Yellow border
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

  Widget _buildVoucherCard(Map<String, dynamic> voucher) {
    const Color primaryYellow = Color(0xFFDBAB27);
    final bool hasVoucher = voucher['has_voucher'] == true;
    final bool hasEverBought = voucher['has_ever_bought'] == true;
    final bool oneTimePurchase = voucher['one_time_purchase'] == true;
    final bool canPurchase = voucher['can_purchase'] == true;
    final int pointsRequired = voucher['points_required'] as int? ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4), // Changed to dark semi-transparent to blend with background
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryYellow.withOpacity(0.3), width: 1.5), // Yellow border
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
          // Voucher Image
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: voucher['image'] != null && voucher['image'].toString().isNotEmpty
                    ? Image.network(
                        voucher['image'],
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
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
                                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFDBAB27)),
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
                              child: Icon(Icons.image, color: Colors.grey, size: 40),
                            ),
                          );
                        },
                      )
                    : Container(
                        width: double.infinity,
                        height: 200,
                        color: Colors.grey[300],
                        child: const Center(
                          child: Icon(Icons.image, color: Colors.grey, size: 40),
                        ),
                      ),
              ),
              // Badge stack - multiple badges can appear
              if (hasVoucher)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'OWNED',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              if (oneTimePurchase && hasEverBought && !hasVoucher)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'ALREADY BOUGHT',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              // One Time Purchase badge - show if oneTimePurchase is true (always show, regardless of purchase status)
              if (oneTimePurchase)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'ONE TIME PURCHASE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          // Voucher Info
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  voucher['name'] ?? 'Voucher',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white, // Changed to white
                  ),
                ),
                if (voucher['description'] != null && voucher['description'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    voucher['description'],
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[300], // Changed to light grey
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.stars, color: Color(0xFFDBAB27), size: 20),
                        const SizedBox(width: 4),
                        Text(
                          '${pointsRequired.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} Points',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFDBAB27),
                          ),
                        ),
                      ],
                    ),
                    // Show Buy button if:
                    // - Not one-time purchase (can buy multiple times)
                    // - OR one-time purchase but not yet bought
                    // - AND can purchase (has enough points)
                    if (!oneTimePurchase || (oneTimePurchase && !hasEverBought))
                      ElevatedButton(
                        onPressed: canPurchase && !_isPurchasing
                            ? () => _purchaseVoucher(voucher)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: canPurchase
                              ? Colors.black.withOpacity(0.4) // Changed to dark semi-transparent
                              : Colors.grey.withOpacity(0.4),
                          foregroundColor: canPurchase ? primaryYellow : Colors.grey[400], // Yellow text when enabled
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                              color: canPurchase ? primaryYellow.withOpacity(0.6) : Colors.grey.withOpacity(0.6),
                              width: 2,
                            ), // Yellow border when enabled
                          ),
                          elevation: 0, // Flat button
                        ),
                        child: _isPurchasing
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(primaryYellow), // Yellow loading indicator
                                ),
                              )
                            : Text(oneTimePurchase && hasEverBought ? 'Already Bought' : 'Buy'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

