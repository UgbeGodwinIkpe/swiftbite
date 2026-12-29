import 'package:flutter/material.dart';
import '../models/delivery.dart';
import '../services/api_service.dart';

class DeliveryProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Delivery> _deliveries = [];
  bool _isLoading = false;
  String? _error;

  List<Delivery> get deliveries => _deliveries;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get activeDeliveries =>
    _deliveries.where((delivery) =>
        delivery.orderStatus != 'Delivered').length;

  int get completedDeliveries =>
      _deliveries.where((delivery) =>
          delivery.orderStatus == 'Delivered').length;

  int get totalDeliveries => _deliveries.length;

  Future<void> fetchDeliveries() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _apiService.getAssignedDeliveries();

      _deliveries = data
          .map((item) => Delivery.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  Future<void> updateStatus({
    required String orderId,
    required String orderStatus,
  }) async {
    try {
      await _apiService.updateDeliveryStatus(
        orderId: orderId,
        orderStatus: orderStatus,
      );

      await fetchDeliveries();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}