
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../models/food_model.dart';
import '../../providers/cart_provider.dart';
import '../../services/api_service.dart';
import '../cart/cart_screen.dart';
import 'food_details_screen.dart';

class RestaurantDetailsScreen extends StatefulWidget {
  final String restaurantName;
  final String restaurantId;

  const RestaurantDetailsScreen({
    super.key,
    required this.restaurantName,
    required this.restaurantId,
  });

  @override
  State<RestaurantDetailsScreen> createState() =>
      _RestaurantDetailsScreenState();
}

class _RestaurantDetailsScreenState
    extends State<RestaurantDetailsScreen> {
  late Future<List<dynamic>> _foodsFuture;

  @override
  void initState() {
    super.initState();
    _loadFoods();
  }

  void _loadFoods() {
    _foodsFuture = ApiService().getFoods(widget.restaurantId);
  }

  String formatPrice(double price) {
    return NumberFormat.currency(
      locale: 'en_NG',
      symbol: '₦',
      decimalDigits: 0,
    ).format(price);
  }

  Food _foodFromJson(Map<String, dynamic> json) {
    return Food(
      id: json['_id'].toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      price: (json['price'] as num).toDouble(),
      category: json['category'] ?? 'Main',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 210,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: const Color(0xFFFFD8C2),
                child: const Icon(
                  Icons.restaurant,
                  size: 100,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  widget.restaurantName,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Delicious meals prepared fresh for you.',
                  style: TextStyle(color: AppColors.grey),
                ),
                const SizedBox(height: 15),
                const Row(
                  children: [
                    Icon(Icons.star, color: Colors.amber, size: 18),
                    SizedBox(width: 5),
                    Text('4.8  ·  20–30 min  ·  Fast Food'),
                  ],
                ),
                const SizedBox(height: 28),
                const Text(
                  'Our Menu',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),

                _buildMenu(),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.itemCount == 0) {
            return const SizedBox.shrink();
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CartScreen(),
                    ),
                  );
                },
                child: Text(
                  'View Cart (${cart.itemCount}) · ${formatPrice(cart.totalPrice)}',
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenu() {
    return FutureBuilder<List<dynamic>>(
      future: _foodsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(35),
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Column(
            children: [
              const Text('Could not load this restaurant menu.'),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _loadFoods();
                  });
                },
                child: const Text('Try Again'),
              ),
            ],
          );
        }

        final foods = snapshot.data ?? [];

        if (foods.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: Text('No food items available yet.'),
            ),
          );
        }

        return Column(
          children: foods.map((item) {
            final food = _foodFromJson(
              Map<String, dynamic>.from(item),
            );

            return _foodCard(context, food);
          }).toList(),
        );
      },
    );
  }


Future<void> _addFoodToCart(Food food) async {
    final cart = context.read<CartProvider>();

    final added = cart.addItem(
      food,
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
              'Would you like to clear it and add food from '
              '${widget.restaurantName} instead?',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },
                child: const Text('Start New Cart'),
              ),
            ],
          );
        },
      );

      if (shouldReplace != true || !mounted) return;

      await cart.clearCart();

      if (!mounted) return;

      cart.addItem(
        food,
        restaurantId: widget.restaurantId,
        restaurantName: widget.restaurantName,
        deliveryTime: '20–30 min',
      );
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${food.name} added to cart'),
        duration: const Duration(seconds: 1),
      ),
    );
  }


  Widget _foodCard(BuildContext context, Food food) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FoodDetailsScreen(
              food: food,
              restaurantId: widget.restaurantId,
              restaurantName: widget.restaurantName,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                food.image,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 100,
                  height: 100,
                  color: AppColors.lightGrey,
                  child: const Icon(Icons.fastfood),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    food.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.grey,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatPrice(food.price),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                _addFoodToCart(food);
              },
              icon: const Icon(
                Icons.add_circle,
                color: AppColors.primary,
                size: 30,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
