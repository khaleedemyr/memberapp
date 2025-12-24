import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiService {
  // Backend lokal untuk development
  // Sesuaikan sesuai environment:
  // - Windows desktop: 'http://localhost:8000/api'
  // - Android Emulator: 'http://10.0.2.2:8000/api'
  // - iOS Simulator: 'http://localhost:8000/api'
  // - Physical Device: 'http://[IP_KOMPUTER]:8000/api' (contoh: 'http://192.168.1.100:8000/api')
  // - Production: 'https://ymsofterp.com/api'
  
  static String get baseUrl {
    // Production server
    return 'https://ymsofterp.com/api';
    
    // Uncomment untuk development lokal:
    // if (kIsWeb) {
    //   // Web platform
    //   return 'http://localhost:8000/api';
    // } else if (Platform.isAndroid) {
    //   // Android - pakai 10.0.2.2 untuk emulator
    //   // Untuk device fisik, ganti dengan IP komputer Anda
    //   return 'http://10.0.2.2:8000/api';
    // } else if (Platform.isWindows) {
    //   // Windows desktop
    //   return 'http://localhost:8000/api';
    // } else {
    //   // iOS atau platform lain
    //   return 'http://localhost:8000/api';
    // }
  }
  
  // Headers untuk API requests
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // GET request
  static Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // POST request
  static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: json.encode(data),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to post data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // PUT request
  static Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: json.encode(data),
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to update data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // DELETE request
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to delete data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Test API connection
  static Future<Map<String, dynamic>> testConnection() async {
    return await get('/test');
  }

  // Health check
  static Future<Map<String, dynamic>> healthCheck() async {
    return await get('/health');
  }

  // ============================================
  // MOBILE MEMBER API ENDPOINTS
  // ============================================
  
  // Get banners (Public - no auth required)
  static Future<List<Map<String, dynamic>>> getBanners() async {
    try {
      final response = await get('/mobile/member/banners');
      if (response['success'] == true && response['data'] != null) {
        return List<Map<String, dynamic>>.from(response['data']);
      }
      return [];
    } catch (e) {
      print('API Error: $e');
      print('Trying URL: $baseUrl/mobile/member/banners');
      rethrow;
    }
  }

  // Get rewards (Requires auth to filter by member points and challenge rewards)
  static Future<dynamic> getRewards({
    String? authToken, 
    String? screen,
    int challengeLimit = 5,
    int challengeOffset = 0,
    int redeemableLimit = 4,
    int redeemableOffset = 0,
  }) async {
    try {
      Map<String, String> headers = ApiService.headers;
      if (authToken != null && authToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $authToken';
      }
      
      // Build URL with optional screen parameter and pagination
      String url = '$baseUrl/mobile/member/rewards';
      final queryParams = <String, String>{};
      if (screen != null && screen.isNotEmpty) {
        queryParams['screen'] = screen;
      }
      if (screen == 'reward') {
        queryParams['challenge_limit'] = challengeLimit.toString();
        queryParams['challenge_offset'] = challengeOffset.toString();
        queryParams['redeemable_limit'] = redeemableLimit.toString();
        queryParams['redeemable_offset'] = redeemableOffset.toString();
      }
      
      if (queryParams.isNotEmpty) {
        url += '?' + queryParams.entries.map((e) => '${e.key}=${e.value}').join('&');
      }
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          // Handle grouped structure for reward screen
          if (screen == 'reward' && data['data'] is Map) {
            // For reward screen, return grouped structure with pagination
            final result = data['data'] as Map<String, dynamic>;
            if (data['pagination'] != null) {
              result['pagination'] = data['pagination'];
            }
            return result;
          } else {
            // For home screen or default, data is flat array
            return List<Map<String, dynamic>>.from(data['data']);
          }
        }
        return screen == 'reward' ? {} : [];
      } else if (response.statusCode == 401) {
        // Unauthenticated - return empty list or handle as needed
        print('Unauthenticated request to rewards endpoint');
        return [];
      } else {
        throw Exception('Failed to load rewards: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
      print('Trying URL: $baseUrl/mobile/member/rewards');
      rethrow;
    }
  }

  // Get challenges (Public - no auth required)
  static Future<List<Map<String, dynamic>>> getChallenges() async {
    try {
      print('Calling API: $baseUrl/mobile/member/challenges');
      final response = await get('/mobile/member/challenges');
      print('Challenges API Response: $response');
      if (response['success'] == true && response['data'] != null) {
        final data = List<Map<String, dynamic>>.from(response['data']);
        print('Challenges data count: ${data.length}');
        return data;
      } else {
        print('API returned success=false or data is null');
        print('Response: $response');
      }
      return [];
    } catch (e) {
      print('API Error getting challenges: $e');
      print('Trying URL: $baseUrl/mobile/member/challenges');
      rethrow;
    }
  }

  // Get challenge detail (Public - no auth required, but includes progress if authenticated)
  static Future<Map<String, dynamic>?> getChallengeDetail(int id, {String? authToken}) async {
    try {
      Map<String, dynamic> response;
      if (authToken != null) {
        response = await getWithAuth('/mobile/member/challenges/$id', authToken: authToken);
      } else {
        response = await get('/mobile/member/challenges/$id');
      }
      
      if (response['success'] == true && response['data'] != null) {
        return Map<String, dynamic>.from(response['data']);
      }
      return null;
    } catch (e) {
      print('API Error getting challenge detail: $e');
      return null;
    }
  }

  // Start a challenge (Auth required)
  static Future<Map<String, dynamic>> startChallenge(int challengeId, {required String authToken}) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/member/challenges/$challengeId/start'),
        headers: headers,
        body: json.encode({}),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to start challenge: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Claim challenge reward (Auth required)
  static Future<Map<String, dynamic>> claimChallengeReward(
    int challengeId, {
    required String authToken,
    int? selectedItemId,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final body = <String, dynamic>{};
      if (selectedItemId != null) {
        body['selected_item_id'] = selectedItemId;
      }
      
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/member/rewards/challenge/$challengeId/claim'),
        headers: headers,
        body: json.encode(body),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to claim reward: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Get transaction detail (Auth required)
  static Future<Map<String, dynamic>> getTransactionDetail(int transactionId, {required String authToken}) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      print('Transaction Detail API: Calling $baseUrl/mobile/member/points/transaction/$transactionId');
      final response = await http.get(
        Uri.parse('$baseUrl/mobile/member/points/transaction/$transactionId'),
        headers: headers,
      );
      
      print('Transaction Detail API: Status Code: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Transaction Detail API: Decoded data: $data');
        return data;
      } else {
        final errorBody = json.decode(response.body);
        print('Transaction Detail API: Error response: $errorBody');
        throw Exception('Failed to load transaction detail: ${response.statusCode} - ${errorBody['message'] ?? 'Unknown error'}');
      }
    } catch (e) {
      print('Transaction Detail API: Exception: $e');
      throw Exception('Network error: $e');
    }
  }

  // Get point history (Auth required)
  static Future<Map<String, dynamic>> getPointHistory({
    required String authToken,
    int page = 1,
    int limit = 5,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final uri = Uri.parse('$baseUrl/mobile/member/points/history')
          .replace(queryParameters: {
            'page': page.toString(),
            'limit': limit.toString(),
          });
      
      print('History API: Calling $uri');
      final response = await http.get(
        uri,
        headers: headers,
      );
      
      print('History API: Status Code: ${response.statusCode}');
      print('History API: Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('History API: Decoded data: $data');
        if (data['success'] == true && data['data'] != null) {
          final historyList = List<Map<String, dynamic>>.from(data['data']);
          final pagination = data['pagination'] != null 
              ? Map<String, dynamic>.from(data['pagination'])
              : null;
          print('History API: Returning ${historyList.length} transactions');
          return {
            'data': historyList,
            'pagination': pagination,
          };
        }
        print('History API: No data or success=false');
        return {
          'data': [],
          'pagination': null,
        };
      } else {
        final errorBody = json.decode(response.body);
        print('History API: Error response: $errorBody');
        throw Exception('Failed to load point history: ${response.statusCode} - ${errorBody['message'] ?? 'Unknown error'}');
      }
    } catch (e) {
      print('History API: Exception: $e');
      throw Exception('Network error: $e');
    }
  }

  // Get points expiring detail (Auth required) - list of all expiring points
  static Future<List<Map<String, dynamic>>> getPointsExpiringDetail({required String authToken}) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.get(
        Uri.parse('$baseUrl/mobile/member/points/expiring-detail'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
        return [];
      } else {
        throw Exception('Failed to load expiring points detail: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Get points expiring soon (Auth required)
  static Future<Map<String, dynamic>?> getPointsExpiringSoon({required String authToken}) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.get(
        Uri.parse('$baseUrl/mobile/member/points/expiring-soon'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return Map<String, dynamic>.from(data['data']);
        }
        return null;
      } else {
        throw Exception('Failed to load expiring points: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Refresh challenge progress (Auth required)
  static Future<Map<String, dynamic>> refreshChallengeProgress(int challengeId, {required String authToken}) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/member/challenges/$challengeId/refresh'),
        headers: headers,
        body: json.encode({}),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to refresh progress: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Get brands (Public - no auth required)
  static Future<List<Map<String, dynamic>>> getBrands() async {
    try {
      final response = await get('/mobile/member/brands');
      if (response['success'] == true && response['data'] != null) {
        return List<Map<String, dynamic>>.from(response['data']);
      }
      return [];
    } catch (e) {
      print('API Error: $e');
      print('Trying URL: $baseUrl/mobile/member/brands');
      rethrow;
    }
  }

  // Get brand detail by ID (Public - no auth required)
  static Future<Map<String, dynamic>?> getBrandDetail(int brandId) async {
    try {
      final response = await get('/mobile/member/brands/$brandId');
      if (response['success'] == true && response['data'] != null) {
        return Map<String, dynamic>.from(response['data']);
      }
      return null;
    } catch (e) {
      print('API Error: $e');
      print('Trying URL: $baseUrl/mobile/member/brands/$brandId');
      rethrow;
    }
  }

  // Get brands for rewards (from brands table)
  static Future<List<Map<String, dynamic>>> getBrandsForRewards() async {
    try {
      final response = await get('/mobile/member/rewards/brands');
      if (response['success'] == true && response['data'] != null) {
        return List<Map<String, dynamic>>.from(response['data']);
      }
      return [];
    } catch (e) {
      print('API Error getting brands for rewards: $e');
      return [];
    }
  }

  // Get outlets per brand with redeemable rewards
  static Future<Map<String, dynamic>?> getBrandOutletsWithRewards({String? authToken, required int brandId}) async {
    try {
      Map<String, String> headers = ApiService.headers;
      if (authToken != null) {
        headers['Authorization'] = 'Bearer $authToken';
      }
      
      final response = await http.get(
        Uri.parse('$baseUrl/mobile/member/rewards/brands/$brandId/outlets'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return Map<String, dynamic>.from(data['data']);
        }
      }
      return null;
    } catch (e) {
      print('API Error getting brand outlets with rewards: $e');
      return null;
    }
  }

  // Get FAQs (Public - no auth required)
  static Future<List<Map<String, dynamic>>> getFaqs() async {
    try {
      final response = await get('/mobile/member/faqs');
      if (response['success'] == true && response['data'] != null) {
        return List<Map<String, dynamic>>.from(response['data']);
      }
      return [];
    } catch (e) {
      print('API Error: $e');
      print('Trying URL: $baseUrl/mobile/member/faqs');
      rethrow;
    }
  }

  // Get What's On items grouped by category (Public - no auth required)
  static Future<List<Map<String, dynamic>>> getWhatsOn() async {
    try {
      final response = await get('/mobile/member/whats-on');
      if (response['success'] == true && response['data'] != null) {
        return List<Map<String, dynamic>>.from(response['data']);
      }
      return [];
    } catch (e) {
      print('API Error: $e');
      print('Trying URL: $baseUrl/mobile/member/whats-on');
      rethrow;
    }
  }

  // Get Terms & Conditions (Public - no auth required)
  static Future<Map<String, dynamic>?> getTermsConditions() async {
    try {
      final response = await get('/mobile/member/terms-conditions');
      if (response['success'] == true && response['data'] != null) {
        return Map<String, dynamic>.from(response['data']);
      }
      return null;
    } catch (e) {
      print('API Error: $e');
      print('Trying URL: $baseUrl/mobile/member/terms-conditions');
      rethrow;
    }
  }

  // Get About Us (Public - no auth required)
  static Future<Map<String, dynamic>?> getAboutUs() async {
    try {
      final response = await get('/mobile/member/about-us');
      if (response['success'] == true && response['data'] != null) {
        return Map<String, dynamic>.from(response['data']);
      }
      return null;
    } catch (e) {
      print('API Error: $e');
      print('Trying URL: $baseUrl/mobile/member/about-us');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> getBenefits() async {
    try {
      final response = await get('/mobile/member/benefits');
      if (response['success'] == true && response['data'] != null) {
        return List<Map<String, dynamic>>.from(response['data']);
      }
      return [];
    } catch (e) {
      print('API Error getting benefits: $e');
      print('Trying URL: $baseUrl/mobile/member/benefits');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> getContactUs() async {
    try {
      final response = await get('/mobile/member/contact-us');
      if (response['success'] == true && response['data'] != null) {
        return List<Map<String, dynamic>>.from(response['data']);
      }
      return [];
    } catch (e) {
      print('API Error getting contact us: $e');
      print('Trying URL: $baseUrl/mobile/member/contact-us');
      rethrow;
    }
  }

  // GET request with authentication
  static Future<Map<String, dynamic>> getWithAuth(String endpoint, {required String authToken}) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<Map<String, dynamic>> getVouchers({
    required String authToken,
    int limit = 5,
    int offset = 0,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final uri = Uri.parse('$baseUrl/mobile/member/vouchers')
          .replace(queryParameters: {
            'limit': limit.toString(),
            'offset': offset.toString(),
          });
      
      final response = await http.get(uri, headers: headers);
      
      print('Vouchers API Status: ${response.statusCode}');
      print('Vouchers API Response: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return {
            'vouchers': List<Map<String, dynamic>>.from(data['data'] ?? []),
            'pagination': data['pagination'] ?? {
              'total': 0,
              'limit': limit,
              'offset': offset,
              'has_more': false,
            },
          };
        }
        return {
          'vouchers': <Map<String, dynamic>>[],
          'pagination': {
            'total': 0,
            'limit': limit,
            'offset': offset,
            'has_more': false,
          },
        };
      } else if (response.statusCode == 401) {
        // Token expired or invalid
        throw Exception('Authentication failed. Please login again.');
      } else {
        throw Exception('Failed to load vouchers: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error getting vouchers: $e');
      print('Trying URL: $baseUrl/mobile/member/vouchers');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getVoucherStore({
    required String authToken,
    int limit = 10,
    int offset = 0,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final uri = Uri.parse('$baseUrl/mobile/member/vouchers/store')
          .replace(queryParameters: {
            'limit': limit.toString(),
            'offset': offset.toString(),
          });
      
      final response = await http.get(uri, headers: headers);
      
      print('Voucher Store API Status: ${response.statusCode}');
      print('Voucher Store API Response: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return {
            'vouchers': List<Map<String, dynamic>>.from(data['data'] ?? []),
            'pagination': data['pagination'] ?? {
              'total': 0,
              'limit': limit,
              'offset': offset,
              'has_more': false,
            },
            'member_points': data['member_points'] ?? 0,
          };
        }
        return {
          'vouchers': <Map<String, dynamic>>[],
          'pagination': {
            'total': 0,
            'limit': limit,
            'offset': offset,
            'has_more': false,
          },
          'member_points': 0,
        };
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        throw Exception('Failed to load voucher store: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error getting voucher store: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> purchaseVoucher({
    required String authToken,
    required int voucherId,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final uri = Uri.parse('$baseUrl/mobile/member/vouchers/purchase');
      
      final response = await http.post(
        uri,
        headers: headers,
        body: json.encode({
          'voucher_id': voucherId,
        }),
      );
      
      print('Purchase Voucher API Status: ${response.statusCode}');
      print('Purchase Voucher API Response: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return {
            'success': true,
            'message': data['message'] ?? 'Voucher berhasil dibeli',
            'data': data['data'] ?? {},
          };
        }
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to purchase voucher',
        };
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Failed to purchase voucher',
        };
      }
    } catch (e) {
      print('API Error purchasing voucher: $e');
      rethrow;
    }
  }

  // ============================================
  // DEVICE TOKEN MANAGEMENT (Protected - requires auth)
  // ============================================
  
  // Register device token (requires authentication token)
  static Future<Map<String, dynamic>> registerDeviceToken({
    required String deviceToken,
    required String deviceType, // 'android', 'ios', 'web'
    String? deviceId,
    String? appVersion,
    String? authToken,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      if (authToken != null) {
        headers['Authorization'] = 'Bearer $authToken';
      }
      
      print('Device Token Register URL: $baseUrl/mobile/member/device-token/register');
      print('Request Body: ${json.encode({
        'device_token': deviceToken.substring(0, deviceToken.length > 20 ? 20 : deviceToken.length) + '...',
        'device_type': deviceType,
        'device_id': deviceId != null ? (deviceId.length > 20 ? deviceId.substring(0, 20) + '...' : deviceId) : null,
        'app_version': appVersion,
      })}');
      
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/member/device-token/register'),
        headers: headers,
        body: json.encode({
          'device_token': deviceToken,
          'device_type': deviceType,
          'device_id': deviceId,
          'app_version': appVersion,
        }),
      );
      
      print('Device Token API Status Code: ${response.statusCode}');
      print('Device Token API Response Body: ${response.body}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        throw Exception('Failed to register device token: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('API Error registering device token: $e');
      print('Error type: ${e.runtimeType}');
      rethrow;
    }
  }

  // Unregister device token (requires authentication token)
  static Future<Map<String, dynamic>> unregisterDeviceToken({
    required String deviceToken,
    String? authToken,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      if (authToken != null) {
        headers['Authorization'] = 'Bearer $authToken';
      }
      
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/member/device-token/unregister'),
        headers: headers,
        body: json.encode({
          'device_token': deviceToken,
        }),
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to unregister device token: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // Get all active device tokens (requires authentication token)
  static Future<List<Map<String, dynamic>>> getDeviceTokens({
    String? authToken,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      if (authToken != null) {
        headers['Authorization'] = 'Bearer $authToken';
      }
      
      final response = await http.get(
        Uri.parse('$baseUrl/mobile/member/device-token'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
        return [];
      } else {
        throw Exception('Failed to get device tokens: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // ============================================
  // AUTHENTICATION (Public & Protected)
  // ============================================
  
  // Register new member (Public)
  static Future<Map<String, dynamic>> register({
    required String email,
    required String namaLengkap,
    required String mobilePhone,
    required String tanggalLahir,
    required String jenisKelamin, // 'L' or 'P'
    required int pekerjaanId, // Changed from optional to required
    required String password,
    String? pin,
    String? referralMemberId,
  }) async {
    try {
      final data = <String, dynamic>{
        'email': email,
        'nama_lengkap': namaLengkap,
        'mobile_phone': mobilePhone,
        'tanggal_lahir': tanggalLahir,
        'jenis_kelamin': jenisKelamin,
        'pekerjaan_id': pekerjaanId, // Always include pekerjaan_id as it's required
        'password': password,
      };
      
      // Only include pin if it's not null and not empty
      if (pin != null && pin.isNotEmpty) {
        data['pin'] = pin;
      }
      
      if (referralMemberId != null && referralMemberId.isNotEmpty) {
        data['referral_member_id'] = referralMemberId;
      }
      
      try {
        final response = await http.post(
          Uri.parse('$baseUrl/mobile/member/auth/register'),
          headers: headers,
          body: json.encode(data),
        );
        
        final responseBody = json.decode(response.body);
        
        if (response.statusCode == 200 || response.statusCode == 201) {
          return responseBody;
        } else {
          // Handle validation errors (422) with better error messages
          if (response.statusCode == 422) {
            return {
              'success': false,
              'message': responseBody['message'] ?? 'Validation error',
              'error_type': responseBody['error_type'],
              'errors': responseBody['errors'],
              'suggestion': responseBody['suggestion'],
            };
          }
          throw Exception(responseBody['message'] ?? 'Registration failed');
        }
      } catch (e) {
        if (e is http.ClientException || e.toString().contains('Exception')) {
          rethrow;
        }
        throw Exception('Network error: $e');
      }
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // Login member (Public)
  static Future<Map<String, dynamic>> login({
    required String email, // Can be email or mobile_phone
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/member/auth/login'),
        headers: headers,
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );
      
      final responseData = json.decode(response.body);
      
      // Return response data even if status code is not 200/201
      // This allows the UI to handle error messages properly
      return responseData;
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // Forgot password (Public)
  static Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) async {
    try {
      final response = await post('/mobile/member/auth/forgot-password', {
        'email': email,
      });
      
      return response;
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // Logout member (Protected)
  static Future<Map<String, dynamic>> logout({
    required String authToken,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/member/auth/logout'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to logout: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // Update notification preference (Protected)
  static Future<Map<String, dynamic>> updateNotificationPreference({
    required String authToken,
    required bool allowNotification,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/member/auth/update-notification-preference'),
        headers: headers,
        body: json.encode({
          'allow_notification': allowNotification,
        }),
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to update notification preference: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // Change password (Protected)
  static Future<Map<String, dynamic>> changePassword({
    required String authToken,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/member/auth/change-password'),
        headers: headers,
        body: json.encode({
          'current_password': currentPassword,
          'new_password': newPassword,
        }),
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to change password: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // Change mobile number (Protected)
  static Future<Map<String, dynamic>> changeMobileNumber({
    required String authToken,
    required String newMobileNumber,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/member/auth/change-mobile-number'),
        headers: headers,
        body: json.encode({
          'new_mobile_number': newMobileNumber,
        }),
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to change mobile number: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // Update profile (Protected)
  static Future<Map<String, dynamic>> updateProfile({
    required String authToken,
    required String email,
    required String namaLengkap,
    required String tanggalLahir,
    required String jenisKelamin,
    int? pekerjaanId,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.put(
        Uri.parse('$baseUrl/mobile/member/auth/update-profile'),
        headers: headers,
        body: json.encode({
          'email': email,
          'nama_lengkap': namaLengkap,
          'tanggal_lahir': tanggalLahir,
          'jenis_kelamin': jenisKelamin,
          'pekerjaan_id': pekerjaanId,
        }),
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to update profile: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // Get outlets for feedback (Protected)
  static Future<List<Map<String, dynamic>>> getFeedbackOutlets({required String authToken}) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      headers['Content-Type'] = 'application/json';
      headers['Accept'] = 'application/json';
      
      final response = await http.get(
        Uri.parse('$baseUrl/mobile/member/feedback/outlets'),
        headers: headers,
      );
      
      print('Get Outlets Response Status: ${response.statusCode}');
      print('Get Outlets Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final outlets = List<Map<String, dynamic>>.from(data['data']);
          print('Outlets loaded: ${outlets.length}');
          return outlets;
        } else {
          print('API returned success=false or data is null');
          throw Exception(data['message'] ?? 'Failed to load outlets');
        }
      } else {
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to load outlets: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error getting outlets: $e');
      rethrow;
    }
  }

  // Get member's feedback list (Protected)
  static Future<List<Map<String, dynamic>>> getFeedbacks({required String authToken}) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      headers['Content-Type'] = 'application/json';
      headers['Accept'] = 'application/json';
      
      final response = await http.get(
        Uri.parse('$baseUrl/mobile/member/feedback'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }
      return [];
    } catch (e) {
      print('API Error getting feedbacks: $e');
      return [];
    }
  }

  // Reply to feedback (Protected)
  static Future<Map<String, dynamic>> replyFeedback({
    required String authToken,
    required int feedbackId,
    required String message,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/member/feedback/$feedbackId/reply'),
        headers: headers,
        body: json.encode({
          'message': message,
        }),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        final errorBody = json.decode(response.body);
        String errorMessage = 'Failed to reply feedback';
        
        if (errorBody['errors'] != null) {
          // Validation errors
          final errors = errorBody['errors'] as Map<String, dynamic>;
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            errorMessage = firstError[0] as String;
          } else if (firstError is String) {
            errorMessage = firstError;
          }
        } else if (errorBody['message'] != null) {
          errorMessage = errorBody['message'] as String;
        } else if (errorBody['error'] != null) {
          errorMessage = errorBody['error'] as String;
        }
        
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // Submit feedback (Protected)
  static Future<Map<String, dynamic>> submitFeedback({
    required String authToken,
    required String subject,
    required String message,
    int? rating,
    int? outletId,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/member/feedback'),
        headers: headers,
        body: json.encode({
          'subject': subject,
          'message': message,
          'rating': rating,
          'outlet_id': outletId,
        }),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to submit feedback: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // Get current authenticated member (Protected)
  static Future<Map<String, dynamic>> getProfile({
    required String authToken,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      print('Getting profile from: $baseUrl/mobile/member/auth/me');
      print('Token (first 20 chars): ${authToken.substring(0, authToken.length > 20 ? 20 : authToken.length)}...');
      
      final response = await http.get(
        Uri.parse('$baseUrl/mobile/member/auth/me'),
        headers: headers,
      );
      
      print('Profile API Status Code: ${response.statusCode}');
      print('Profile API Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Profile API Decoded: $data');
        return data;
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        throw Exception('Failed to get profile: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('API Error getting profile: $e');
      print('Error type: ${e.runtimeType}');
      rethrow;
    }
  }

  // Get occupations list (Public)
  static Future<List<Map<String, dynamic>>> getOccupations() async {
    try {
      final response = await get('/mobile/member/auth/occupations');
      if (response['success'] == true && response['data'] != null) {
        return List<Map<String, dynamic>>.from(response['data']);
      }
      return [];
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // Upload profile photo (requires authentication token)
  static Future<Map<String, dynamic>> uploadProfilePhoto({
    required String photoPath,
    required String authToken,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/mobile/member/auth/upload-photo');
      final request = http.MultipartRequest('POST', uri);
      
      // Add authorization header
      request.headers['Authorization'] = 'Bearer $authToken';
      
      // Add photo file
      request.files.add(
        await http.MultipartFile.fromPath('photo', photoPath),
      );
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to upload photo: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // Get notifications (requires authentication token)
  static Future<List<Map<String, dynamic>>> getNotifications({
    required String authToken,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.get(
        Uri.parse('$baseUrl/mobile/member/notifications'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        } else if (data['data'] != null) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
        return [];
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        throw Exception('Failed to get notifications: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error getting notifications: $e');
      rethrow;
    }
  }

  // Get unread notifications count (requires authentication token)
  static Future<int> getUnreadNotificationCount({
    required String authToken,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.get(
        Uri.parse('$baseUrl/mobile/member/notifications/unread-count'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['count'] ?? 0;
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        return 0; // Return 0 on error instead of throwing
      }
    } catch (e) {
      print('API Error getting unread count: $e');
      return 0; // Return 0 on error
    }
  }

  // Mark notification as read (requires authentication token)
  static Future<bool> markNotificationAsRead({
    required String notificationId,
    required String authToken,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/member/notifications/$notificationId/read'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] ?? false;
      } else {
        return false;
      }
    } catch (e) {
      print('API Error marking notification as read: $e');
      return false;
    }
  }

  // Mark all notifications as read (requires authentication token)
  static Future<bool> markAllNotificationsAsRead({
    required String authToken,
  }) async {
    try {
      final headers = Map<String, String>.from(ApiService.headers);
      headers['Authorization'] = 'Bearer $authToken';
      
      final response = await http.post(
        Uri.parse('$baseUrl/mobile/member/notifications/read-all'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] ?? false;
      } else {
        return false;
      }
    } catch (e) {
      print('API Error marking all notifications as read: $e');
      return false;
    }
  }

  // Check app version for update
  static Future<Map<String, dynamic>?> checkAppVersion({
    required String currentVersion,
    required String platform, // 'android' or 'ios'
  }) async {
    try {
      print('[API] Checking app version - Current: $currentVersion, Platform: $platform');
      final response = await post('/mobile/member/app/check-version', {
        'current_version': currentVersion,
        'platform': platform,
      });
      
      print('[API] App version check response: $response');
      
      if (response['success'] == true) {
        print('[API] Version check successful - needs_update: ${response['needs_update']}, latest_version: ${response['latest_version']}');
        return response;
      } else {
        print('[API] Version check failed - success: false, message: ${response['message'] ?? 'No message'}');
      }
      return null;
    } catch (e, stackTrace) {
      print('[API] Error checking app version: $e');
      print('[API] Stack trace: $stackTrace');
      return null;
    }
  }
}
