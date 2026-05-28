import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/firebase_image.dart';
import '../../widgets/quantity_selector.dart';
import '../../widgets/section_header.dart';
import '../checkout/checkout_screen.dart';
import '../products/product_list_screen.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  Future<void> _updateQuantity(
    BuildContext context,
    WidgetRef ref,
    String productId,
    int quantity,
  ) async {
    if (quantity < 1) {
      await ref.read(cartViewModelProvider).removeFromCart(productId);
      return;
    }

    await ref.read(cartViewModelProvider).updateQuantity(
          productId: productId,
          quantity: quantity,
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartViewModel = ref.watch(cartViewModelProvider);

    if (cartViewModel.isLoading && cartViewModel.items.isEmpty) {
      return const AppLoader(label: 'Loading your cart...');
    }

    if (cartViewModel.items.isEmpty) {
      return EmptyState(
        title: 'Your cart is feeling light',
        message: 'Add standout pieces to your bag and they will appear here.',
        icon: Icons.shopping_bag_outlined,
        actionLabel: 'Browse products',
        onAction: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ProductListScreen(title: 'All Products'),
            ),
          );
        },
      );
    }

    return RefreshIndicator(
      onRefresh: cartViewModel.loadCart,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppConstants.horizontalPadding,
          18,
          AppConstants.horizontalPadding,
          110,
        ),
        children: [
          SectionHeader(
            title: 'Your cart',
            actionLabel: '${cartViewModel.itemCount} items',
          ),
          const SizedBox(height: 16),
          ...cartViewModel.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FirebaseImage(
                        source: item.imageUrl,
                        height: 92,
                        width: 82,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              formatCurrency(item.price),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                QuantitySelector(
                                  quantity: item.quantity,
                                  onDecrease: () => _updateQuantity(
                                    context,
                                    ref,
                                    item.productId,
                                    item.quantity - 1,
                                  ),
                                  onIncrease: () => _updateQuantity(
                                    context,
                                    ref,
                                    item.productId,
                                    item.quantity + 1,
                                  ),
                                ),
                                const Spacer(),
                                TextButton.icon(
                                  onPressed: () => ref
                                      .read(cartViewModelProvider)
                                      .removeFromCart(item.productId),
                                  icon: const Icon(Icons.delete_outline),
                                  label: const Text('Remove'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  _SummaryRow(
                    label: 'Subtotal',
                    value: formatCurrency(cartViewModel.subtotal),
                  ),
                  const SizedBox(height: 10),
                  _SummaryRow(
                    label: 'Delivery',
                    value: formatCurrency(cartViewModel.deliveryFee),
                  ),
                  const Divider(height: 26),
                  _SummaryRow(
                    label: 'Total',
                    value: formatCurrency(cartViewModel.total),
                    emphasize: true,
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CheckoutScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.lock_outline),
                    label: const Text('Proceed to checkout'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style = emphasize
        ? Theme.of(context).textTheme.titleLarge
        : Theme.of(context).textTheme.bodyLarge;

    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }
}
