import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../model/product.dart';
import '../../model/style_match_result.dart';
import '../../model/logo_analysis_result.dart';
import 'style_mismatch_widget.dart';

/// Product card with style-based highlighting
class StyleHighlightedProductCard extends StatelessWidget {
  final Product product;
  final ProductRecommendation? recommendation;
  final bool isHighlighted;
  final VoidCallback? onTap;
  final VoidCallback? onMismatchInfo;

  const StyleHighlightedProductCard({
    super.key,
    required this.product,
    this.recommendation,
    this.isHighlighted = false,
    this.onTap,
    this.onMismatchInfo,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final score = recommendation?.compatibilityScore ?? 0.5;

    return Card(
      elevation: isHighlighted ? 4 : 1,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side:
            isHighlighted
                ? BorderSide(color: _getHighlightColor(score), width: 2)
                : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_buildImage(theme), _buildContent(theme)],
        ),
      ),
    );
  }

  Widget _buildImage(ThemeData theme) {
    return Stack(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child:
              product.imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                    imageUrl: product.imageUrl,
                    fit: BoxFit.cover,
                    placeholder:
                        (context, url) => Container(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                    errorWidget:
                        (context, url, error) => Container(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: Icon(
                            Icons.image_not_supported,
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
                  )
                  : Container(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.image,
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                      size: 48,
                    ),
                  ),
        ),
        if (isHighlighted) _buildHighlightBadge(theme),
        if (recommendation != null && recommendation!.compatibilityScore < 0.5)
          _buildMismatchIndicator(theme),
      ],
    );
  }

  Widget _buildHighlightBadge(ThemeData theme) {
    final score = recommendation?.compatibilityScore ?? 0.7;

    return Positioned(
      top: 8,
      right: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _getHighlightColor(score),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, size: 14, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              'Great Match',
              style: theme.textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMismatchIndicator(ThemeData theme) {
    return Positioned(
      top: 8,
      left: 8,
      child: StyleMismatchIndicator(
        mismatchSeverity: 1.0 - (recommendation?.compatibilityScore ?? 0.5),
        onTap: onMismatchInfo,
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.name,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          if (recommendation != null) ...[
            _buildCompatibilityBar(theme),
            const SizedBox(height: 8),
            if (recommendation!.strengths.isNotEmpty) _buildStrengths(theme),
          ],
          const SizedBox(height: 8),
          Text(
            '\$${product.price.toStringAsFixed(2)}',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompatibilityBar(ThemeData theme) {
    final score = recommendation!.compatibilityScore;
    final percentage = (score * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Style Match',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            Text(
              '$percentage%',
              style: theme.textTheme.labelSmall?.copyWith(
                color: _getHighlightColor(score),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: score,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(
              _getHighlightColor(score),
            ),
            minHeight: 4,
          ),
        ),
      ],
    );
  }

  Widget _buildStrengths(ThemeData theme) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children:
          recommendation!.strengths.take(2).map((strength) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withOpacity(0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                strength,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                  fontSize: 10,
                ),
              ),
            );
          }).toList(),
    );
  }

  Color _getHighlightColor(double score) {
    if (score >= 0.8) return Colors.green;
    if (score >= 0.6) return Colors.lightGreen;
    if (score >= 0.4) return Colors.orange;
    return Colors.red;
  }
}

/// Grid of style-highlighted products
class StyleHighlightedProductGrid extends StatelessWidget {
  final List<Product> products;
  final List<ProductRecommendation> recommendations;
  final Function(Product)? onProductTap;
  final Function(Product, ProductRecommendation?)? onMismatchInfo;
  final int crossAxisCount;
  final double childAspectRatio;

  const StyleHighlightedProductGrid({
    super.key,
    required this.products,
    required this.recommendations,
    this.onProductTap,
    this.onMismatchInfo,
    this.crossAxisCount = 2,
    this.childAspectRatio = 0.65,
  });

  @override
  Widget build(BuildContext context) {
    // Create a map for quick lookup
    final recommendationMap = <int, ProductRecommendation>{};
    for (final rec in recommendations) {
      recommendationMap[rec.productId] = rec;
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final recommendation = recommendationMap[product.id];

        return StyleHighlightedProductCard(
          product: product,
          recommendation: recommendation,
          isHighlighted: recommendation?.isHighlighted ?? false,
          onTap: onProductTap != null ? () => onProductTap!(product) : null,
          onMismatchInfo:
              onMismatchInfo != null
                  ? () => onMismatchInfo!(product, recommendation)
                  : null,
        );
      },
    );
  }
}

/// Header showing style filter status
class StyleFilterHeader extends StatelessWidget {
  final LogoStyle? logoStyle;
  final int totalProducts;
  final int highlightedCount;
  final VoidCallback? onClearFilter;

  const StyleFilterHeader({
    super.key,
    this.logoStyle,
    required this.totalProducts,
    required this.highlightedCount,
    this.onClearFilter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2)),
        ),
      ),
      child: Row(
        children: [
          if (logoStyle != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.style,
                    size: 16,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    logoStyle!.displayName,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              '$highlightedCount of $totalProducts products recommended',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
          if (onClearFilter != null)
            TextButton.icon(
              onPressed: onClearFilter,
              icon: const Icon(Icons.clear, size: 16),
              label: const Text('Clear'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
        ],
      ),
    );
  }
}
