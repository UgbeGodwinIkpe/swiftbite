
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order_model.dart';
import '../models/restaurant_model.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:5000/api';

  Future<Map<String, String>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');

    if (token == null || token.isEmpty) {
      throw Exception('Please log in to continue.');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<Restaurant>> getRestaurants() async {
    final response = await http.get(
      Uri.parse('$baseUrl/restaurants'),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      return (decoded['data'] as List)
          .map((item) => Restaurant.fromJson(item))
          .toList();
    }

    throw Exception('Failed to load restaurants');
  }

  Future<List<dynamic>> getFoods(String restaurantId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/foods/$restaurantId'),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return decoded['data'];
    }

    throw Exception('Failed to load food menu');
  }


  Future<Map<String, dynamic>> placeOrder({
    required String customerName,
    required String phone,
    required String address,
    required String paymentMethod,
    required String restaurantId,
    required List<Map<String, dynamic>> items,
  }) async {
    final headers = await _authHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: headers,
      body: jsonEncode({
        'customerName': customerName,
        'phone': phone,
        'address': address,
        'paymentMethod': paymentMethod,
        'restaurantId': restaurantId,
        'items': items,
      }),
    );

    final decoded = jsonDecode(response.body);

    if (response.statusCode == 201 && decoded['success'] == true) {
      return Map<String, dynamic>.from(decoded['data']);
    }

    throw Exception(
      decoded['message'] ?? 'Failed to place order',
    );
  }


  Future<List<OrderModel>> getOrders() async {
    final headers = await _authHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/orders'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      return (decoded['data'] as List)
          .map((item) => OrderModel.fromJson(item))
          .toList();
    }

    throw Exception('Failed to load orders');
  }


}
