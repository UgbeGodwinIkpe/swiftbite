
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../models/food_model.dart';
import '../../providers/cart_provider.dart';

class FoodDetailsScreen extends StatefulWidget {
  final Food food;
  final String restaurantName;
  final String restaurantId;

  const FoodDetailsScreen({
    super.key,
    required this.food,
    required this.restaurantName,
    required this.restaurantId,
  });

  @override
  State<FoodDetailsScreen> createState() =>
      _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends State<FoodDetailsScreen> {
  int quantity = 1;

  String formatPrice(double price) {
    return NumberFormat.currency(
      locale: 'en_NG',
      symbol: '₦',
      decimalDigits: 0,
    ).format(price);
  }

  
  Future<void> _addToCart() async {
    final cart = context.read<CartProvider>();

    final added = cart.addItem(
      widget.food,
      restaurantId: widget.restaurantId,
      restaurantName: widget.restaurantName,
      deliveryTime: '20–30 min',
    );

    if (!added) {
      final shouldReplace = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Start a new cart?'),
            content: Text(
              'Your cart contains items from ${cart.restaurantName}. '
              'Would you like to replace them with food from '
              '${widget.restaurantName}?',
            ),
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () =>
                    Navigator.pop(dialogContext, true),
                child: const Text('Start New Cart'),
              ),
            ],
          );
        },
      );

      if (shouldReplace != true || !mounted) return;

      await cart.clearCart();

      if (!mounted) return;

      for (int i = 0; i < quantity; i++) {
        cart.addItem(
          widget.food,
          restaurantId: widget.restaurantId,
          restaurantName: widget.restaurantName,
          deliveryTime: '20–30 min',
        );
      }
    } else {
      for (int i = 1; i < quantity; i++) {
        cart.addItem(
          widget.food,
          restaurantId: widget.restaurantId,
          restaurantName: widget.restaurantName,
          deliveryTime: '20–30 min',
        );
      }
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.food.name} added to cart'),
      ),
    );

    Navigator.pop(context);
  }


  @override
  Widget build(BuildContext context) {
    final food = widget.food;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Food Details'),
        backgroundColor: AppColors.background,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                food.image,
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 250,
                  width: double.infinity,
                  color: AppColors.lightGrey,
                  child: const Icon(
                    Icons.fastfood,
                    size: 80,
                    color: AppColors.grey,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            Text(
              food.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              formatPrice(food.price),
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                const Icon(
                  Icons.restaurant,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.restaurantName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            const Row(
              children: [
                Icon(
                  Icons.delivery_dining,
                  color: AppColors.grey,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  'Estimated delivery: 20–30 min',
                  style: TextStyle(color: AppColors.grey),
                ),
              ],
            ),

            const SizedBox(height: 25),

            const Text(
              'Description',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              food.description.isNotEmpty
                  ? food.description
                  : 'A delicious meal prepared fresh for you.',
              style: const TextStyle(
                color: AppColors.grey,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Quantity',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                IconButton(
                  onPressed: quantity > 1
                      ? () {
                          setState(() {
                            quantity--;
                          });
                        }
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                  color: AppColors.primary,
                ),

                Text(
                  '$quantity',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                IconButton(
                  onPressed: () {
                    setState(() {
                      quantity++;
                    });
                  },
                  icon: const Icon(Icons.add_circle_outline),
                  color: AppColors.primary,
                ),
              ],
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _addToCart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 17),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Add to Cart · ${formatPrice(food.price * quantity)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
