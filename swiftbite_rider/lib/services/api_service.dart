
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Change this address if you're using a physical device.
  static const String baseUrl = 'http://localhost:5000/api';

  Future<Map<String, String>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');

    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('authToken', token);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('authToken');
  }


  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );

    final decoded = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        decoded['success'] == true) {
      final user = Map<String, dynamic>.from(
        decoded['data']['user'],
      );

      if (user['role'] != 'delivery') {
        throw Exception('This account is not registered as a rider.');
      }

      await saveToken(decoded['data']['token']);

      return user;
    }

    throw Exception(
      decoded['message'] ?? 'Login failed.',
    );
  }

  Future<List<dynamic>> getAssignedDeliveries() async {
    final response = await http.get(
      Uri.parse('$baseUrl/orders/rider/assigned'),
      headers: await _authHeaders(),
    );

    final decoded = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        decoded['success'] == true) {
      return decoded['data'] as List<dynamic>;
    }

    throw Exception(
      decoded['message'] ?? 'Failed to fetch assigned deliveries.',
    );
  }

  Future<void> updateDeliveryStatus({
    required String orderId,
    required String orderStatus,
  }) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/orders/$orderId/status'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'orderStatus': orderStatus,
      }),
    );

    final decoded = jsonDecode(response.body);

    if (response.statusCode != 200 ||
        decoded['success'] != true) {
      throw Exception(
        decoded['message'] ?? 'Failed to update delivery status.',
      );
    }
  }

}
