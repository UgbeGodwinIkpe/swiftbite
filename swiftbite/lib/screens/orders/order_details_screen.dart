
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../models/order_model.dart';

class OrderDetailsScreen extends StatelessWidget {
  final OrderModel order;

  const OrderDetailsScreen({
    super.key,
    required this.order,
  });

  String formatPrice(double price) {
    return NumberFormat.currency(
      locale: 'en_NG',
      symbol: '₦',
      decimalDigits: 0,
    ).format(price);
  }

  String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'preparing':
        return Colors.orange;
      case 'on the way':
        return Colors.blue;
      default:
        return AppColors.primary;
    }
  }

  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.grey,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(height: 24),
          ...children,
        ],
      ),
    );
  }
  Widget orderProgressTracker() {
    const statuses = [
      'Pending',
      'Preparing',
      'On the way',
      'Delivered',
    ];

    final currentIndex = statuses.indexOf(order.orderStatus);

    return sectionCard(
      title: 'Order Progress',
      children: [
        for (int i = 0; i < statuses.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Icon(
                      i <= currentIndex
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: i <= currentIndex
                          ? AppColors.primary
                          : AppColors.grey,
                      size: 23,
                    ),
                    if (i != statuses.length - 1)
                      Container(
                        width: 2,
                        height: 25,
                        color: i < currentIndex
                            ? AppColors.primary
                            : AppColors.lightGrey,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    statuses[i],
                    style: TextStyle(
                      fontWeight: i == currentIndex
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: i <= currentIndex
                          ? AppColors.dark
                          : AppColors.grey,
                    ),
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
    final color = statusColor(order.orderStatus);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Order Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          sectionCard(
            title: 'Order Information',
            children: [
              detailRow('Order ID', order.id),
              detailRow('Date', formatDate(order.createdAt)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Order Status',
                    style: TextStyle(
                      color: AppColors.grey,
                      fontSize: 13,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.orderStatus,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          orderProgressTracker(),

          sectionCard(
            title: 'Items Ordered',
            children: [
              ...order.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.quantity}x ${item.name}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      Text(
                        formatPrice(item.price * item.quantity),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          sectionCard(
            title: 'Price Summary',
            children: [
              detailRow('Subtotal', formatPrice(order.subtotal)),
              detailRow(
                'Delivery Fee',
                formatPrice(order.deliveryFee),
              ),
              const Divider(height: 20),
              detailRow('Total', formatPrice(order.total)),
            ],
          ),

          sectionCard(
            title: 'Delivery Information',
            children: [
              detailRow('Customer', order.customerName),
              detailRow('Phone', order.phone),
              detailRow('Address', order.address),
            ],
          ),

          sectionCard(
            title: 'Payment Information',
            children: [
              detailRow('Payment Method', order.paymentMethod),
              detailRow('Payment Status', order.paymentStatus),
              if (order.paymentMethod == 'Card Payment (Demo)')
                const Text(
                  'Demo payment option only. No real card payment '
                  'has been processed.',
                  style: TextStyle(
                    color: AppColors.grey,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
