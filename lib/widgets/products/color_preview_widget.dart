import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/color_recommendation.dart';
import '../../Provider/color_harmonizer_provider.dart';

/// Widget that shows a preview of how a logo will look on a product color
class ColorPreviewWidget extends ConsumerWidget {
  final Color productColor;
  final Uint8List? logoBytes;
  final List<Color> logoColors;
  final double previewSize;

  const ColorPreviewWidget({
    Key? key,
    required this.productColor,
    this.logoBytes,
    required this.logoColors,
    this.previewSize = 100,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (logoColors.isEmpty) {
      return _buildSimplePreview();
    }

    // Get compatibility for the dominant logo color
    final dominantLogoColor = logoColors.first;
    final compatibilityParams = ColorCompatibilityParams(
      logoColor: dominantLogoColor,
      productColor: productColor,
    );

    final compatibilityAsync = ref.watch(
      colorCompatibilityProvider(compatibilityParams),
    );

    return compatibilityAsync.when(
      data: (compatibility) => _buildPreviewWithCompatibility(compatibility),
      loading: () => _buildSimplePreview(),
      error: (_, __) => _buildSimplePreview(),
    );
  }

  Widget _buildSimplePreview() {
    return Container(
      width: previewSize,
      height: previewSize,
      decoration: BoxDecoration(
        color: productColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child:
          logoBytes != null
              ? Center(
                child: Image.memory(
                  logoBytes!,
                  width: previewSize * 0.6,
                  height: previewSize * 0.6,
                  fit: BoxFit.contain,
                ),
              )
              : const Center(child: Icon(Icons.image, color: Colors.white54)),
    );
  }

  Widget _buildPreviewWithCompatibility(ColorCompatibility compatibility) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          children: [
            Container(
              width: previewSize,
              height: previewSize,
              decoration: BoxDecoration(
                color: productColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _getCompatibilityBorderColor(compatibility.score),
                  width: 2,
                ),
              ),
              child:
                  logoBytes != null
                      ? Center(
                        child: Image.memory(
                          logoBytes!,
                          width: previewSize * 0.6,
                          height: previewSize * 0.6,
                          fit: BoxFit.contain,
                        ),
                      )
                      : const Center(
                        child: Icon(Icons.image, color: Colors.white54),
                      ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: _CompatibilityBadge(score: compatibility.score),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          compatibility.harmonyType.displayName,
          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Color _getCompatibilityBorderColor(double score) {
    if (score >= 0.8) return Colors.green;
    if (score >= 0.6) return Colors.lightGreen;
    if (score >= 0.4) return Colors.orange;
    return Colors.red;
  }
}

/// Badge showing compatibility score
class _CompatibilityBadge extends StatelessWidget {
  final double score;

  const _CompatibilityBadge({required this.score});

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    IconData icon;

    if (score >= 0.8) {
      backgroundColor = Colors.green;
      icon = Icons.check_circle;
    } else if (score >= 0.6) {
      backgroundColor = Colors.lightGreen;
      icon = Icons.thumb_up;
    } else if (score >= 0.4) {
      backgroundColor = Colors.orange;
      icon = Icons.warning;
    } else {
      backgroundColor = Colors.red;
      icon = Icons.error;
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: Icon(icon, size: 12, color: Colors.white),
    );
  }
}

/// Widget that displays color theory explanation
class ColorTheoryExplanationWidget extends ConsumerWidget {
  final Color logoColor;
  final Color recommendedColor;

  const ColorTheoryExplanationWidget({
    Key? key,
    required this.logoColor,
    required this.recommendedColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final explanationParams = ColorExplanationParams(
      recommendedColor: recommendedColor,
      logoColor: logoColor,
    );

    final explanation = ref.watch(colorExplanationProvider(explanationParams));

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: Colors.blue[700], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              explanation,
              style: TextStyle(
                fontSize: 12,
                color: Colors.blue[900],
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget showing color harmony schemes
class ColorHarmonySchemesWidget extends ConsumerWidget {
  final Color baseColor;
  final Function(Color) onColorSelected;

  const ColorHarmonySchemesWidget({
    Key? key,
    required this.baseColor,
    required this.onColorSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schemes = ref.watch(colorSchemesProvider(baseColor));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Color Schemes',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        ...schemes.map(
          (scheme) =>
              _ColorSchemeRow(scheme: scheme, onColorSelected: onColorSelected),
        ),
      ],
    );
  }
}

class _ColorSchemeRow extends StatelessWidget {
  final HarmonyColorScheme scheme;
  final Function(Color) onColorSelected;

  const _ColorSchemeRow({required this.scheme, required this.onColorSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            scheme.name,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              // Base color
              _ColorCircle(
                color: scheme.baseColor,
                isBase: true,
                onTap: () => onColorSelected(scheme.baseColor),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward, size: 12, color: Colors.grey),
              const SizedBox(width: 4),
              // Harmony colors
              ...scheme.colors.map(
                (color) => Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: _ColorCircle(
                    color: color,
                    isBase: false,
                    onTap: () => onColorSelected(color),
                  ),
                ),
              ),
            ],
          ),
          Text(
            scheme.description,
            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

class _ColorCircle extends StatelessWidget {
  final Color color;
  final bool isBase;
  final VoidCallback onTap;

  const _ColorCircle({
    required this.color,
    required this.isBase,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isBase ? 28 : 24,
        height: isBase ? 28 : 24,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isBase ? Colors.black : Colors.grey[400]!,
            width: isBase ? 2 : 1,
          ),
          boxShadow:
              isBase
                  ? [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                  : null,
        ),
      ),
    );
  }
}
