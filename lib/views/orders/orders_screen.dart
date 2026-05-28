import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersViewModel = ref.watch(ordersViewModelProvider);

    if (ordersViewModel.isLoading && ordersViewModel.orders.isEmpty) {
      return const AppLoader(label: 'Loading your orders...');
    }

    if (ordersViewModel.errorMessage != null &&
        ordersViewModel.orders.isEmpty) {
      return ErrorState(
        title: 'Unable to load orders',
        message: ordersViewModel.errorMessage!,
        onRetry: ordersViewModel.loadOrders,
      );
    }

    if (ordersViewModel.orders.isEmpty) {
      return const EmptyState(
        title: 'No orders yet',
        message: 'Once you place an order, your purchase history will appear here.',
        icon: Icons.receipt_long_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: ordersViewModel.loadOrders,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppConstants.horizontalPadding,
          18,
          AppConstants.horizontalPadding,
          110,
        ),
        children: [
          Text(
            'Order history',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Track your completed and active purchases.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          ...ordersViewModel.orders.map(
            (order) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Order #${order.id.substring(0, 6)}',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondarySurface,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              order.status,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        formatOrderDate(order.createdAt),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      ...order.items.take(3).map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text('${item.name} x${item.quantity}'),
                                  ),
                                  Text(formatCurrency(item.totalPrice)),
                                ],
                              ),
                            ),
                          ),
                      if (order.items.length > 3)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            '+ ${order.items.length - 3} more items',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      const Divider(height: 26),
                      Row(
                        children: [
                          const Expanded(child: Text('Delivery address')),
                          Flexible(
                            child: Text(
                              order.deliveryDetails.fullAddress,
                              textAlign: TextAlign.end,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            'Total',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const Spacer(),
                          Text(
                            formatCurrency(order.total),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
