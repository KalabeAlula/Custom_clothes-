import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../model/color_recommendation.dart';
import '../../Provider/color_harmonizer_provider.dart';

/// Widget that displays color recommendations based on logo colors
class ColorRecommendationWidget extends ConsumerWidget {
  final List<Color> logoColors;
  final List<Color> availableProductColors;
  final Function(Color, bool) onColorSelected;
  final List<Color> selectedColors;
  final bool showExplanations;

  const ColorRecommendationWidget({
    Key? key,
    required this.logoColors,
    required this.availableProductColors,
    required this.onColorSelected,
    required this.selectedColors,
    this.showExplanations = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Generate recommendations when logo colors change
    if (logoColors.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(colorRecommendationProvider.notifier)
            .generateRecommendations(
              logoColors,
              availableProductColors: availableProductColors,
            );
      });
    }

    final recommendationState = ref.watch(colorRecommendationProvider);

    if (logoColors.isEmpty) {
      return const SizedBox.shrink();
    }

    if (recommendationState.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(8.0),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (recommendationState.error != null) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
          'Unable to load color recommendations',
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
      );
    }

    final recommendations = recommendationState.availableRecommendations;
    if (recommendations.isEmpty) {
      return const SizedBox.shrink();
    }

    // Get top 5 recommendations
    final topRecommendations = recommendations.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.auto_awesome, size: 16, color: Colors.amber[700]),
            const SizedBox(width: 4),
            Text(
              'AI Recommended Colors',
              style: GoogleFonts.oswald(
                fontSize: 14,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              topRecommendations.map((recommendation) {
                return _RecommendedColorChip(
                  recommendation: recommendation,
                  isSelected: selectedColors.any(
                    (c) => _colorsMatch(c, recommendation.recommendedColor),
                  ),
                  onTap: () {
                    final isCurrentlySelected = selectedColors.any(
                      (c) => _colorsMatch(c, recommendation.recommendedColor),
                    );
                    // Find the matching available color
                    final matchingColor = availableProductColors.firstWhere(
                      (c) => _colorsMatch(c, recommendation.recommendedColor),
                      orElse: () => recommendation.recommendedColor,
                    );
                    onColorSelected(matchingColor, !isCurrentlySelected);
                  },
                  showExplanation: showExplanations,
                );
              }).toList(),
        ),
      ],
    );
  }

  bool _colorsMatch(Color c1, Color c2) {
    // Allow some tolerance for color matching
    const tolerance = 30;
    final rDiff = (c1.r.toInt() - c2.r.toInt()).abs();
    final gDiff = (c1.g.toInt() - c2.g.toInt()).abs();
    final bDiff = (c1.b.toInt() - c2.b.toInt()).abs();
    return rDiff + gDiff + bDiff < tolerance;
  }
}

/// Individual recommended color chip with tooltip
class _RecommendedColorChip extends StatelessWidget {
  final ColorRecommendation recommendation;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showExplanation;

  const _RecommendedColorChip({
    required this.recommendation,
    required this.isSelected,
    required this.onTap,
    required this.showExplanation,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message:
          showExplanation
              ? '${recommendation.colorName}\n${recommendation.harmonyType.displayName}\n${recommendation.explanation}'
              : recommendation.colorName,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? Colors.amber[50] : Colors.grey[100],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? Colors.amber[700]! : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: recommendation.recommendedColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black26),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                recommendation.colorName,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black87,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const SizedBox(width: 4),
              _HarmonyBadge(harmonyType: recommendation.harmonyType),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small badge showing the harmony type
class _HarmonyBadge extends StatelessWidget {
  final ColorHarmonyType harmonyType;

  const _HarmonyBadge({required this.harmonyType});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;

    switch (harmonyType) {
      case ColorHarmonyType.complementary:
        icon = Icons.contrast;
        color = Colors.purple;
        break;
      case ColorHarmonyType.analogous:
        icon = Icons.gradient;
        color = Colors.blue;
        break;
      case ColorHarmonyType.triadic:
        icon = Icons.change_history;
        color = Colors.green;
        break;
      case ColorHarmonyType.splitComplementary:
        icon = Icons.call_split;
        color = Colors.orange;
        break;
      case ColorHarmonyType.monochromatic:
        icon = Icons.tonality;
        color = Colors.grey;
        break;
      case ColorHarmonyType.tetradic:
        icon = Icons.crop_square;
        color = Colors.teal;
        break;
      case ColorHarmonyType.neutral:
        icon = Icons.circle_outlined;
        color = Colors.grey;
        break;
    }

    return Tooltip(
      message: harmonyType.description,
      child: Icon(icon, size: 14, color: color),
    );
  }
}
