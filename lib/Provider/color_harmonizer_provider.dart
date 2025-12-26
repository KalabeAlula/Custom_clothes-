import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../Core/color_harmonizer.dart';
import '../model/color_recommendation.dart';

/// Provider for the ColorHarmonizer service
final colorHarmonizerProvider = Provider<ColorHarmonizer>((ref) {
  return ColorHarmonizer();
});

/// State for color recommendations
class ColorRecommendationState {
  final List<ColorRecommendation> recommendations;
  final bool isLoading;
  final String? error;
  final List<Color> logoColors;

  const ColorRecommendationState({
    this.recommendations = const [],
    this.isLoading = false,
    this.error,
    this.logoColors = const [],
  });

  ColorRecommendationState copyWith({
    List<ColorRecommendation>? recommendations,
    bool? isLoading,
    String? error,
    List<Color>? logoColors,
  }) {
    return ColorRecommendationState(
      recommendations: recommendations ?? this.recommendations,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      logoColors: logoColors ?? this.logoColors,
    );
  }

  /// Get recommendations filtered by availability
  List<ColorRecommendation> get availableRecommendations =>
      recommendations.where((r) => r.isAvailable).toList();

  /// Get top recommendations (highest compatibility scores)
  List<ColorRecommendation> getTopRecommendations(int count) {
    final sorted = List<ColorRecommendation>.from(recommendations)
      ..sort((a, b) => b.compatibilityScore.compareTo(a.compatibilityScore));
    return sorted.take(count).toList();
  }

  /// Get recommendations by harmony type
  List<ColorRecommendation> getByHarmonyType(ColorHarmonyType type) {
    return recommendations.where((r) => r.harmonyType == type).toList();
  }
}

/// Notifier for managing color recommendations
class ColorRecommendationNotifier
    extends StateNotifier<ColorRecommendationState> {
  final ColorHarmonizer _harmonizer;

  ColorRecommendationNotifier(this._harmonizer)
    : super(const ColorRecommendationState());

  /// Generate color recommendations for logo colors
  Future<void> generateRecommendations(
    List<Color> logoColors, {
    List<Color>? availableProductColors,
  }) async {
    if (logoColors.isEmpty) {
      state = const ColorRecommendationState();
      return;
    }

    state = state.copyWith(
      isLoading: true,
      error: null,
      logoColors: logoColors,
    );

    try {
      final recommendations = await _harmonizer.getHarmoniousColors(
        logoColors,
        availableProductColors: availableProductColors,
      );

      state = state.copyWith(
        recommendations: recommendations,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Clear recommendations
  void clearRecommendations() {
    state = const ColorRecommendationState();
  }

  /// Update available product colors and refresh recommendations
  Future<void> updateAvailableColors(List<Color> availableProductColors) async {
    if (state.logoColors.isEmpty) return;

    await generateRecommendations(
      state.logoColors,
      availableProductColors: availableProductColors,
    );
  }
}

/// Provider for color recommendation state
final colorRecommendationProvider = StateNotifierProvider<
  ColorRecommendationNotifier,
  ColorRecommendationState
>((ref) {
  final harmonizer = ref.watch(colorHarmonizerProvider);
  return ColorRecommendationNotifier(harmonizer);
});

/// Provider for checking color compatibility
final colorCompatibilityProvider = FutureProvider.family<
  ColorCompatibility,
  ColorCompatibilityParams
>((ref, params) async {
  final harmonizer = ref.watch(colorHarmonizerProvider);
  return harmonizer.checkCompatibility(params.logoColor, params.productColor);
});

/// Parameters for color compatibility check
class ColorCompatibilityParams {
  final Color logoColor;
  final Color productColor;

  const ColorCompatibilityParams({
    required this.logoColor,
    required this.productColor,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ColorCompatibilityParams &&
          runtimeType == other.runtimeType &&
          logoColor == other.logoColor &&
          productColor == other.productColor;

  @override
  int get hashCode => logoColor.hashCode ^ productColor.hashCode;
}

/// Provider for generating color schemes
final colorSchemesProvider = Provider.family<List<HarmonyColorScheme>, Color>((
  ref,
  baseColor,
) {
  final harmonizer = ref.watch(colorHarmonizerProvider);
  return harmonizer.generateColorSchemes(baseColor);
});

/// Provider for color explanation
final colorExplanationProvider =
    Provider.family<String, ColorExplanationParams>((ref, params) {
      final harmonizer = ref.watch(colorHarmonizerProvider);
      return harmonizer.explainColorChoice(
        params.recommendedColor,
        params.logoColor,
      );
    });

/// Parameters for color explanation
class ColorExplanationParams {
  final Color recommendedColor;
  final Color logoColor;

  const ColorExplanationParams({
    required this.recommendedColor,
    required this.logoColor,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ColorExplanationParams &&
          runtimeType == other.runtimeType &&
          recommendedColor == other.recommendedColor &&
          logoColor == other.logoColor;

  @override
  int get hashCode => recommendedColor.hashCode ^ logoColor.hashCode;
}
