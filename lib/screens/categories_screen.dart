import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/reward.dart' as reward_model;
import 'category_rewards_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<String> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      // Get auth token for authenticated request
      final token = await AuthService.getUserToken();
      final rewardsData = await ApiService.getRewards(authToken: token);
      final rewards = rewardsData.map((json) => reward_model.Reward.fromJson(json)).toList();
      
      // Extract unique categories
      final Set<String> uniqueCategories = {};
      for (var reward in rewards) {
        if (reward.categoryName != null && reward.categoryName!.isNotEmpty) {
          uniqueCategories.add(reward.categoryName!);
        }
      }
      
      setState(() {
        _categories = uniqueCategories.toList()..sort();
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading categories: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryYellow = Color(0xFFDBAB27); // Fine Gold

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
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
              AppBar(
                backgroundColor: Colors.transparent,
                title: const Text(
                  'CATEGORIES',
                  style: TextStyle(
                    color: Colors.white, // Changed to white
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                elevation: 0,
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
              : _categories.isEmpty
                  ? const Center(
                      child: Text(
                        'No categories available',
                        style: TextStyle(color: Colors.white), // Changed to white
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        return _buildCategoryCard(category);
                      },
                    ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(String category) {
    const Color primaryYellow = Color(0xFFDBAB27);

    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CategoryRewardsScreen(categoryName: category),
              ),
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18.0), // Increased padding
            child: Row(
              children: [
                // Icon container
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: primaryYellow.withOpacity(0.2), // Yellow background for icon
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: primaryYellow.withOpacity(0.4), width: 1),
                  ),
                  child: Icon(
                    Icons.category,
                    color: primaryYellow,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                // Category name
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white, // Changed to white
                          fontSize: 18, // Increased font size
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'View rewards in this category',
                        style: TextStyle(
                          color: Colors.grey[300], // Light grey subtitle
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                // Arrow icon
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryYellow.withOpacity(0.1), // Yellow background for arrow
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios,
                    color: primaryYellow, // Yellow arrow
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

