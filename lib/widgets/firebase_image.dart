import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers.dart';
import '../core/theme/app_colors.dart';

class FirebaseImage extends ConsumerWidget {
  const FirebaseImage({
    required this.source,
    super.key,
    this.fit = BoxFit.cover,
    this.height,
    this.width,
    this.borderRadius,
  });

  final String source;
  final BoxFit fit;
  final double? height;
  final double? width;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (source.trim().isEmpty) {
      return _ImagePlaceholder(
        height: height,
        width: width,
        borderRadius: borderRadius,
      );
    }

    final imageUrl = ref.watch(resolvedImageUrlProvider(source));

    return imageUrl.when(
      data: (url) {
        if (url.trim().isEmpty) {
          return _ImagePlaceholder(
            height: height,
            width: width,
            borderRadius: borderRadius,
          );
        }

        final image = CachedNetworkImage(
          imageUrl: url,
          fit: fit,
          height: height,
          width: width,
          placeholder:
              (_, _) => const Center(
                child: SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
              ),
          errorWidget: (_, _, _) => const Icon(Icons.image_not_supported),
        );

        if (borderRadius == null) {
          return image;
        }

        return ClipRRect(borderRadius: borderRadius!, child: image);
      },
      loading:
          () => _ImagePlaceholder(
            height: height,
            width: width,
            borderRadius: borderRadius,
            showLoader: true,
          ),
      error:
          (_, _) => _ImagePlaceholder(
            height: height,
            width: width,
            borderRadius: borderRadius,
          ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({
    this.height,
    this.width,
    this.borderRadius,
    this.showLoader = false,
  });

  final double? height;
  final double? width;
  final BorderRadius? borderRadius;
  final bool showLoader;

  @override
  Widget build(BuildContext context) {
    final child = Container(
      height: height,
      width: width,
      color: AppColors.secondarySurface,
      child: Center(
        child:
            showLoader
                ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                )
                : const Icon(
                  Icons.image_outlined,
                  color: AppColors.textSecondary,
                ),
      ),
    );

    if (borderRadius == null) {
      return child;
    }

    return ClipRRect(borderRadius: borderRadius!, child: child);
  }
}
