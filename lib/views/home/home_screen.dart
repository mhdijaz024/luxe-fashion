import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../models/product_model.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/banner_slider.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/error_state.dart';
import '../../widgets/product_card.dart';
import '../../widgets/section_header.dart';
import '../products/product_detail_screen.dart';
import '../products/product_list_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _openProductDetail(
    BuildContext context,
    ProductModel product,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }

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
    final homeViewModel = ref.watch(homeViewModelProvider);
    final profileViewModel = ref.watch(profileViewModelProvider);
    final firstName = profileViewModel.user?.name.split(' ').first ?? 'Style';

    if (homeViewModel.isLoading &&
        homeViewModel.categories.isEmpty &&
        homeViewModel.featuredProducts.isEmpty) {
      return const AppLoader(label: 'Loading your storefront...');
    }

    if (homeViewModel.errorMessage != null &&
        homeViewModel.categories.isEmpty &&
        homeViewModel.featuredProducts.isEmpty) {
      return ErrorState(
        title: 'Unable to load home',
        message: homeViewModel.errorMessage!,
        onRetry: homeViewModel.loadHome,
      );
    }

    return RefreshIndicator(
      onRefresh: homeViewModel.loadHome,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppConstants.horizontalPadding,
          18,
          AppConstants.horizontalPadding,
          110,
        ),
        children: [
          _HeroCard(
            firstName: firstName,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder:
                      (_) => const ProductListScreen(title: 'All Products'),
                ),
              );
            },
          ),
          const SizedBox(height: 28),
          if (homeViewModel.featuredProducts.isNotEmpty) ...[
            BannerSlider(
              products: homeViewModel.featuredProducts.take(5).toList(),
              onTap: (product) => _openProductDetail(context, product),
            ),
            const SizedBox(height: 28),
          ],
          SectionHeader(
            title: 'Shop by category',
            actionLabel: 'Browse all',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder:
                      (_) => const ProductListScreen(title: 'All Products'),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 136,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: homeViewModel.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final category = homeViewModel.categories[index];
                return CategoryChip(
                  category: category,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder:
                            (_) => ProductListScreen(
                              title: category.name,
                              initialCategoryId: category.id,
                            ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 28),
          SectionHeader(
            title: 'Featured today',
            actionLabel: 'View all',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder:
                      (_) => const ProductListScreen(title: 'All Products'),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          _FeaturedGrid(
            products: homeViewModel.featuredProducts,
            onTapProduct: (product) => _openProductDetail(context, product),
            onAddToCart: (product) => _addToCart(context, ref, product),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.firstName, required this.onTap});

  final String firstName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E1B18), Color(0xFF5F4938), Color(0xFFB9885B)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello, $firstName',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 10),
          Text(
            'A curated wardrobe for every moment.',
            style: Theme.of(
              context,
            ).textTheme.displayMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            'Explore standout layers, refined tailoring, and modern essentials.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accentSoft,
              foregroundColor: AppColors.primary,
            ),
            icon: const Icon(Icons.arrow_outward_rounded),
            label: const Text('Shop now'),
          ),
        ],
      ),
    );
  }
}

class _FeaturedGrid extends StatelessWidget {
  const _FeaturedGrid({
    required this.products,
    required this.onTapProduct,
    required this.onAddToCart,
  });

  final List<ProductModel> products;
  final ValueChanged<ProductModel> onTapProduct;
  final ValueChanged<ProductModel> onAddToCart;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: Text('No featured products available yet.')),
      );
    }

    final crossAxisCount = MediaQuery.sizeOf(context).width > 700 ? 3 : 2;

    return GridView.builder(
      itemCount: products.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.62,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(
          product: product,
          onTap: () => onTapProduct(product),
          onAddToCart: () => onAddToCart(product),
        );
      },
    );
  }
}
