
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../providers/cart_provider.dart';
import '../orders/order_success_screen.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';


class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  

  String paymentMethod = 'Cash on Delivery';
  bool isLoading = false;

  static const double deliveryFee = 1000;

  String formatPrice(double price) {
    return NumberFormat.currency(
      locale: 'en_NG',
      symbol: '₦',
      decimalDigits: 0,
    ).format(price);
  }

  @override
void initState() {
  super.initState();
  _loadUserDetails();
}

Future<void> _loadUserDetails() async {
    try {
      final user = await AuthService().getCurrentUser();

      if (!mounted) return;

      nameController.text = user['name'] ?? '';
      phoneController.text = user['phone'] ?? '';
      addressController.text=user["address"] ?? '';
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not load saved details. Please enter them manually.',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

 
  Future<void> placeOrder() async {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all delivery details'),
        ),
      );
      return;
    }

    final cart = context.read<CartProvider>();

    if (cart.itemCount == 0) return;
    
    if (cart.restaurantId == null) {
      // print({"cart.restaurantId": cart.restaurantId});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Restaurant information is missing. Please add your items again.'),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final orderItems = cart.items.entries.map((entry) {
        return {
          'foodId': entry.key,
          'quantity': entry.value,
        };
      }).toList();

      final order = await ApiService().placeOrder(
        customerName: nameController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        paymentMethod: paymentMethod,
        restaurantId: cart.restaurantId!,
        items: orderItems,
      );

      if (!mounted) return;

      // Use the totals calculated by the backend.
      final total = (order['total'] as num).toDouble();

      final savedItems = (order['items'] as List).map((item) {
        return {
          'name': item['name'],
          'quantity': item['quantity'],
          'price': (item['price'] as num).toDouble(),
        };
      }).toList();

      final customerName = nameController.text.trim();
      final customerPhone = phoneController.text.trim();
      final address = addressController.text.trim();

      await cart.clearCart();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(
            customerName: customerName,
            phone: customerPhone,
            address: address,
            total: total,
            paymentMethod: paymentMethod,
            items: savedItems,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _sectionTitle('Delivery Information'),
              const SizedBox(height: 15),

              _inputField(
                controller: nameController,
                hint: 'Full name',
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 12),

              _inputField(
                controller: phoneController,
                hint: 'Phone number',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),

              _inputField(
                controller: addressController,
                hint: 'Delivery address',
                icon: Icons.location_on_outlined,
                maxLines: 2,
              ),

              const SizedBox(height: 28),
              _sectionTitle('Payment Method'),
              const SizedBox(height: 12),

              _paymentOption(
                'Cash on Delivery',
                Icons.money,
              ),
              _paymentOption(
                'Card Payment (Demo)',
                Icons.credit_card,
              ),

              const SizedBox(height: 28),
              _sectionTitle('Order Summary'),
              const SizedBox(height: 15),

              ...cart.items.entries.map((entry) {
                final food = cart.getFood(entry.key)!;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${entry.value}x ${food.name}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      Text(
                        formatPrice(food.price * entry.value),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const Divider(height: 25),

              _priceRow('Subtotal', formatPrice(cart.totalPrice)),
              const SizedBox(height: 10),
              _priceRow('Delivery fee', formatPrice(deliveryFee)),
              const Divider(height: 25),

              _priceRow(
                'Total',
                formatPrice(cart.totalPrice + deliveryFee),
                bold: true,
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : placeOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 17),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'Place Order',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primary),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _paymentOption(String title, IconData icon) {
    return RadioListTile<String>(
      value: title,
      groupValue: paymentMethod,
      activeColor: AppColors.primary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      secondary: Icon(icon, color: AppColors.primary),
      onChanged: (value) {
        if (value != null) {
          setState(() => paymentMethod = value);
        }
      },
    );
  }

  Widget _priceRow(
    String title,
    String value, {
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: bold ? AppColors.primary : AppColors.dark,
            fontSize: bold ? 18 : 13,
          ),
        ),
      ],
    );
  }
}
