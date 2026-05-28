import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/product_model.dart';
import '../../widgets/firebase_image.dart';
import '../../widgets/primary_button.dart';

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({
    required this.product,
    super.key,
  });

  final ProductModel product;

  Future<void> _addToCart(BuildContext context, WidgetRef ref) async {
    final success = await ref.read(cartViewModelProvider).addToCart(product);
    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? '${product.name} added to cart'
              : ref.read(cartViewModelProvider).errorMessage ??
                  'Unable to add item',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.horizontalPadding,
          0,
          AppConstants.horizontalPadding,
          32,
        ),
        children: [
          Hero(
            tag: 'product-${product.id}',
            child: FirebaseImage(
              source: product.imageUrl,
              height: 360,
              width: double.infinity,
              borderRadius: BorderRadius.circular(28),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              product.categoryName,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            product.name,
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 12),
          Text(
            formatCurrency(product.price),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.primary,
                ),
          ),
          const SizedBox(height: 18),
          Text(
            'Description',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            product.description.isEmpty
                ? 'No product description has been added yet.'
                : product.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 28),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Why you will love it',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  const _FeatureRow(
                    icon: Icons.checkroom_outlined,
                    text: 'Carefully curated modern fashion with elevated styling.',
                  ),
                  const SizedBox(height: 10),
                  const _FeatureRow(
                    icon: Icons.local_shipping_outlined,
                    text: 'Secure checkout and doorstep delivery.',
                  ),
                  const SizedBox(height: 10),
                  const _FeatureRow(
                    icon: Icons.workspace_premium_outlined,
                    text: 'Smooth storefront browsing, cart flow, and local demo state.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'Add to cart',
            icon: Icons.shopping_bag_outlined,
            onPressed: () => _addToCart(context, ref),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.accent),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }
}
