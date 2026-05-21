import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/order_service.dart';
import '../theme/app_theme.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final OrderService orderService = OrderService();

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Order History'),
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.espresso),
        titleTextStyle: AppTextStyles.h2.copyWith(color: AppColors.espresso),
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: orderService.getOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading orders: ${snapshot.error}'));
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_bag_outlined, size: 64, color: AppColors.mocha),
                  const SizedBox(height: 16),
                  const Text('No orders yet', style: AppTextStyles.h2),
                  const SizedBox(height: 8),
                  const Text('When you place orders, they will appear here.', style: AppTextStyles.body),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(Sp.page),
            itemCount: orders.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final order = orders[index];
              final dateStr = order.createdAt != null
                  ? '${order.createdAt!.year}-${order.createdAt!.month.toString().padLeft(2, '0')}-${order.createdAt!.day.toString().padLeft(2, '0')}'
                  : 'Unknown Date';

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.blushBg,
                  borderRadius: BorderRadius.circular(Rd.card),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Order #${order.id?.substring(0, 8) ?? 'N/A'}', style: AppTextStyles.h3),
                        Text('\$${order.totalAmount.toStringAsFixed(2)}', style: AppTextStyles.h3.copyWith(color: AppColors.coral)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Date: $dateStr', style: AppTextStyles.caption),
                    const SizedBox(height: 4),
                    Text('Items: ${order.items.length}', style: AppTextStyles.caption),
                    const SizedBox(height: 12),
                    const Divider(color: AppColors.border),
                    const SizedBox(height: 12),
                    ...order.items.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${item.quantity}x ${item.product.name} (Size: ${item.selectedSize})', style: AppTextStyles.body),
                              Text('\$${item.totalPrice.toStringAsFixed(2)}', style: AppTextStyles.body),
                            ],
                          ),
                        )),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
