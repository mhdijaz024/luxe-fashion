import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';
import '../models/product_model.dart';
import 'firebase_image.dart';

class BannerSlider extends StatelessWidget {
  const BannerSlider({
    required this.products,
    required this.onTap,
    super.key,
  });

  final List<ProductModel> products;
  final ValueChanged<ProductModel> onTap;

  @override
  Widget build(BuildContext context) {
    return CarouselSlider(
      options: CarouselOptions(
        height: 220,
        viewportFraction: 0.92,
        enlargeCenterPage: true,
        autoPlay: true,
      ),
      items: products.map((product) {
        return GestureDetector(
          onTap: () => onTap(product),
          child: Stack(
            children: [
              Positioned.fill(
                child: FirebaseImage(
                  source: product.imageUrl,
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Color(0x33000000),
                        Color(0xA6000000),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 22,
                right: 22,
                bottom: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Featured drop',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                              ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${product.categoryName} • ${formatCurrency(product.price)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
