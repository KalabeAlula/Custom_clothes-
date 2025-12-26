import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/color_recommendation.dart';
import '../../Provider/color_harmonizer_provider.dart';

/// Enhanced color selector that highlights AI-recommended colors
class EnhancedColorSelector extends ConsumerWidget {
  final List<Color> availableColors;
  final List<Color> selectedColors;
  final List<Color> logoColors;
  final Function(Color, bool) onColorSelected;
  final bool showRecommendationBadges;
  final double colorCircleSize;

  const EnhancedColorSelector({
    Key? key,
    required this.availableColors,
    required this.selectedColors,
    required this.logoColors,
    required this.onColorSelected,
    this.showRecommendationBadges = true,
    this.colorCircleSize = 30,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Generate recommendations if logo colors are available
    if (logoColors.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(colorRecommendationProvider.notifier)
            .generateRecommendations(
              logoColors,
              availableProductColors: availableColors,
            );
      });
    }

    final recommendationState = ref.watch(colorRecommendationProvider);
    final recommendations = recommendationState.recommendations;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children:
          availableColors.map((color) {
            final isSelected = selectedColors.contains(color);
            final recommendation = _findRecommendation(color, recommendations);
            final isRecommended = recommendation != null;

            return _EnhancedColorCircle(
              color: color,
              isSelected: isSelected,
              isRecommended: isRecommended,
              recommendation: recommendation,
              size: colorCircleSize,
              showBadge: showRecommendationBadges && isRecommended,
              onTap: () => onColorSelected(color, !isSelected),
            );
          }).toList(),
    );
  }

  ColorRecommendation? _findRecommendation(
    Color color,
    List<ColorRecommendation> recommendations,
  ) {
    const tolerance = 30;
    for (final rec in recommendations) {
      final rDiff = (color.r.toInt() - rec.recommendedColor.r.toInt()).abs();
      final gDiff = (color.g.toInt() - rec.recommendedColor.g.toInt()).abs();
      final bDiff = (color.b.toInt() - rec.recommendedColor.b.toInt()).abs();
      if (rDiff + gDiff + bDiff < tolerance) {
        return rec;
      }
    }
    return null;
  }
}

class _EnhancedColorCircle extends StatelessWidget {
  final Color color;
  final bool isSelected;
  final bool isRecommended;
  final ColorRecommendation? recommendation;
  final double size;
  final bool showBadge;
  final VoidCallback onTap;

  const _EnhancedColorCircle({
    required this.color,
    required this.isSelected,
    required this.isRecommended,
    this.recommendation,
    required this.size,
    required this.showBadge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tooltipMessage = _buildTooltipMessage();

    return Tooltip(
      message: tooltipMessage,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Main color circle
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _getBorderColor(),
                  width: _getBorderWidth(),
                ),
                boxShadow:
                    isRecommended
                        ? [
                          BoxShadow(
                            color: Colors.amber.withOpacity(0.4),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ]
                        : null,
              ),
              child: Stack(
                children: [
                  // Black background for contrast
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                  ),
                  // Color fill
                  Padding(
                    padding: const EdgeInsets.all(1),
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Recommendation badge
            if (showBadge)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.amber[700],
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    size: 8,
                    color: Colors.white,
                  ),
                ),
              ),
            // Selection checkmark
            if (isSelected)
              Positioned.fill(
                child: Center(
                  child: Icon(
                    Icons.check,
                    size: size * 0.5,
                    color: _getCheckmarkColor(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _buildTooltipMessage() {
    final buffer = StringBuffer();

    // Add color name (using a simple hue-based name)
    buffer.write(_getColorName(color));

    if (recommendation != null) {
      buffer.write('\n\n✨ AI Recommended');
      buffer.write('\n${recommendation!.harmonyType.displayName}');
      buffer.write(
        '\nScore: ${(recommendation!.compatibilityScore * 100).toInt()}%',
      );
    }

    return buffer.toString();
  }

  Color _getBorderColor() {
    if (isSelected) {
      return Colors.black;
    }
    if (isRecommended) {
      return Colors.amber[700]!;
    }
    return Colors.transparent;
  }

  double _getBorderWidth() {
    if (isSelected) return 3;
    if (isRecommended) return 2;
    return 0;
  }

  Color _getCheckmarkColor() {
    // Use contrasting color for checkmark
    final luminance = color.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }

  String _getColorName(Color color) {
    final hsl = HSLColor.fromColor(color);

    if (hsl.saturation < 0.1) {
      if (hsl.lightness > 0.9) return 'White';
      if (hsl.lightness < 0.1) return 'Black';
      return 'Grey';
    }

    final hue = hsl.hue;
    String baseName;

    if (hue < 15 || hue >= 345) {
      baseName = 'Red';
    } else if (hue < 45) {
      baseName = 'Orange';
    } else if (hue < 75) {
      baseName = 'Yellow';
    } else if (hue < 150) {
      baseName = 'Green';
    } else if (hue < 210) {
      baseName = 'Cyan';
    } else if (hue < 270) {
      baseName = 'Blue';
    } else if (hue < 315) {
      baseName = 'Purple';
    } else {
      baseName = 'Pink';
    }

    if (hsl.lightness > 0.7) {
      return 'Light $baseName';
    } else if (hsl.lightness < 0.3) {
      return 'Dark $baseName';
    }

    return baseName;
  }
}

/// Compact color recommendation summary
class ColorRecommendationSummary extends ConsumerWidget {
  final List<Color> logoColors;

  const ColorRecommendationSummary({Key? key, required this.logoColors})
    : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (logoColors.isEmpty) {
      return const SizedBox.shrink();
    }

    final recommendationState = ref.watch(colorRecommendationProvider);

    if (recommendationState.isLoading) {
      return const SizedBox.shrink();
    }

    final topRecommendations = recommendationState.getTopRecommendations(3);
    if (topRecommendations.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.amber[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber[200]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome, size: 16, color: Colors.amber[700]),
          const SizedBox(width: 8),
          Text(
            'Best matches: ',
            style: TextStyle(
              fontSize: 12,
              color: Colors.amber[900],
              fontWeight: FontWeight.w500,
            ),
          ),
          ...topRecommendations.map(
            (rec) => Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: rec.recommendedColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.amber[700]!, width: 1),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
