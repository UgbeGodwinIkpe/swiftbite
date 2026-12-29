import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/delivery_provider.dart';

class MyDeliveriesScreen extends StatefulWidget {
  const MyDeliveriesScreen({super.key});

  @override
  State<MyDeliveriesScreen> createState() =>
      _MyDeliveriesScreenState();
}

class _MyDeliveriesScreenState extends State<MyDeliveriesScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<DeliveryProvider>().fetchDeliveries();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Deliveries'),
      ),
      body: Consumer<DeliveryProvider>(
        builder: (context, provider, child) {
          final activeDeliveries = provider.deliveries
              .where((delivery) => delivery.orderStatus != 'Delivered')
              .toList();

          final completedDeliveries = provider.deliveries
              .where((delivery) => delivery.orderStatus == 'Delivered')
              .toList();
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(provider.error!),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: provider.fetchDeliveries,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          }

          if (activeDeliveries.isEmpty && completedDeliveries.isEmpty) {
            return const Center(
              child: Text('No assigned deliveries yet.'),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.fetchDeliveries,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: activeDeliveries.length +
                  completedDeliveries.length +
                  (activeDeliveries.isNotEmpty ? 1 : 0) +
                  (completedDeliveries.isNotEmpty ? 1 : 0),

              itemBuilder: (context, index) {
                final activeHeaderCount = activeDeliveries.isNotEmpty ? 1 : 0;
                final completedHeaderIndex =
                    activeHeaderCount + activeDeliveries.length;

                if (activeDeliveries.isNotEmpty && index == 0) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Active Deliveries',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }

                if (completedDeliveries.isNotEmpty &&
                    index == completedHeaderIndex) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 12, bottom: 12),
                    child: Text(
                      'Completed Deliveries',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }

                final Delivery = activeDeliveries.isNotEmpty &&
                        index < completedHeaderIndex
                    ? activeDeliveries[index - activeHeaderCount]
                    : completedDeliveries[
                        index - completedHeaderIndex - 1
                      ];

                final delivery = Delivery;

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${delivery.id.substring(0, delivery.id.length >= 6 ? 6 : delivery.id.length)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Restaurant: ${delivery.restaurantName}'),
                        Text('Customer: ${delivery.customerName}'),
                        Text('Phone: ${delivery.phone}'),
                        Text('Address: ${delivery.address}'),
                        Text(
                          'Total: ₦${delivery.total.toStringAsFixed(2)}',
                        ),
                        const SizedBox(height: 8),
                        Text('Status: ${delivery.orderStatus}'),
                        const SizedBox(height: 12),

                        if (delivery.orderStatus == 'Preparing')
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                try {
                                  await provider.updateStatus(
                                    orderId: delivery.id,
                                    orderStatus: 'On the way',
                                  );

                                  if (!context.mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Delivery started successfully!'),
                                    ),
                                  );
                                } catch (e) {
                                  if (!context.mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(e.toString())),
                                  );
                                }
                              },
                              child: const Text('Start Delivery'),
                            ),
                          )
                        else if (delivery.orderStatus == 'On the way')
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                try {
                                  await provider.updateStatus(
                                    orderId: delivery.id,
                                    orderStatus: 'Delivered',
                                  );

                                  if (!context.mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Order marked as delivered!'),
                                    ),
                                  );
                                } catch (e) {
                                  if (!context.mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(e.toString())),
                                  );
                                }
                              },
                              child: const Text('Mark as Delivered'),
                            ),
                          )
                        else if (delivery.orderStatus == 'Delivered')
                          const SizedBox(
                            width: double.infinity,
                            child: Text(
                              'Delivery Completed',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}