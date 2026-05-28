import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../models/product_model.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/error_state.dart';
import '../../widgets/product_card.dart';
import '../products/product_detail_screen.dart';

class ProductListScreen extends ConsumerWidget {
  const ProductListScreen({
    required this.title,
    super.key,
    this.initialCategoryId,
  });

  final String title;
  final String? initialCategoryId;

  Future<void> _addToCart(
    BuildContext context,
    WidgetRef ref,
    ProductModel product,
  ) async {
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
    final viewModel = ref.watch(productViewModelProvider(initialCategoryId));

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: viewModel.isLoading && viewModel.products.isEmpty
          ? const AppLoader(label: 'Loading products...')
          : viewModel.errorMessage != null && viewModel.products.isEmpty
              ? ErrorState(
                  title: 'Unable to load products',
                  message: viewModel.errorMessage!,
                  onRetry: () => viewModel.loadProducts(
                    categoryId: viewModel.selectedCategoryId,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => viewModel.loadProducts(
                    categoryId: viewModel.selectedCategoryId,
                  ),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.horizontalPadding,
                      8,
                      AppConstants.horizontalPadding,
                      32,
                    ),
                    children: [
                      SizedBox(
                        height: 48,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: ChoiceChip(
                                label: const Text('All'),
                                selected: viewModel.selectedCategoryId == null,
                                onSelected: (_) => viewModel.selectCategory(null),
                              ),
                            ),
                            ...viewModel.categories.map(
                              (category) => Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: ChoiceChip(
                                  label: Text(category.name),
                                  selected:
                                      viewModel.selectedCategoryId == category.id,
                                  onSelected: (_) =>
                                      viewModel.selectCategory(category.id),
                                  labelStyle:
                                      Theme.of(context).textTheme.bodyMedium,
                                  selectedColor: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (viewModel.products.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 48),
                            child: Text('No products found for this category.'),
                          ),
                        )
                      else
                        GridView.builder(
                          itemCount: viewModel.products.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount:
                                MediaQuery.sizeOf(context).width > 700 ? 3 : 2,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.62,
                          ),
                          itemBuilder: (context, index) {
                            final product = viewModel.products[index];
                            return ProductCard(
                              product: product,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        ProductDetailScreen(product: product),
                                  ),
                                );
                              },
                              onAddToCart: () => _addToCart(context, ref, product),
                            );
                          },
                        ),
                    ],
                  ),
                ),
    );
  }
}
