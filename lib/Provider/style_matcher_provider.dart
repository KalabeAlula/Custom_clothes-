import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../Core/style_matcher.dart';
import '../model/logo_analysis_result.dart';
import '../model/style_match_result.dart';
import '../model/product.dart';

/// Provider for StyleMatcher service
final styleMatcherProvider = Provider<StyleMatcher>((ref) {
  return StyleMatcher();
});

/// Provider for style detection from logo analysis
final styleDetectionProvider =
    FutureProvider.family<StyleDetectionResult, LogoAnalysisResult>((
      ref,
      analysis,
    ) async {
      final styleMatcher = ref.watch(styleMatcherProvider);
      return styleMatcher.classifyStyle(analysis);
    });

/// Provider for product recommendations based on logo style
final styleBasedProductsProvider = FutureProvider.family<
  List<ProductRecommendation>,
  StyleMatchParams
>((ref, params) async {
  final styleMatcher = ref.watch(styleMatcherProvider);
  return styleMatcher.getMatchingProducts(params.logoStyle, params.products);
});

/// Provider for multi-logo compatibility check
final multiLogoCompatibilityProvider =
    Provider.family<MultiLogoCompatibility, List<LogoStyle>>((ref, logoStyles) {
      final styleMatcher = ref.watch(styleMatcherProvider);
      return styleMatcher.checkMultiLogoCompatibility(logoStyles);
    });

/// Provider for products matching multiple logos
final multiLogoProductsProvider =
    FutureProvider.family<List<ProductRecommendation>, MultiLogoMatchParams>((
      ref,
      params,
    ) async {
      final styleMatcher = ref.watch(styleMatcherProvider);
      return styleMatcher.getProductsForMultipleLogos(
        params.logoStyles,
        params.products,
      );
    });

/// Provider for highlighted product IDs
final highlightedProductsProvider = Provider.family<List<int>, HighlightParams>(
  (ref, params) {
    final styleMatcher = ref.watch(styleMatcherProvider);
    return styleMatcher.getHighlightedProductIds(
      params.logoStyle,
      params.products,
      threshold: params.threshold,
    );
  },
);

/// Provider for style mismatch explanation
final styleMismatchProvider =
    Provider.family<StyleMismatchExplanation, MismatchParams>((ref, params) {
      final styleMatcher = ref.watch(styleMatcherProvider);
      return styleMatcher.explainStyleMismatch(
        params.logoStyle,
        params.product,
      );
    });

/// Parameters for style-based product matching
class StyleMatchParams {
  final LogoStyle logoStyle;
  final List<Product> products;

  const StyleMatchParams({required this.logoStyle, required this.products});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StyleMatchParams &&
          runtimeType == other.runtimeType &&
          logoStyle == other.logoStyle &&
          products.length == other.products.length;

  @override
  int get hashCode => logoStyle.hashCode ^ products.length.hashCode;
}

/// Parameters for multi-logo product matching
class MultiLogoMatchParams {
  final List<LogoStyle> logoStyles;
  final List<Product> products;

  const MultiLogoMatchParams({
    required this.logoStyles,
    required this.products,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MultiLogoMatchParams &&
          runtimeType == other.runtimeType &&
          logoStyles.length == other.logoStyles.length &&
          products.length == other.products.length;

  @override
  int get hashCode => logoStyles.length.hashCode ^ products.length.hashCode;
}

/// Parameters for product highlighting
class HighlightParams {
  final LogoStyle logoStyle;
  final List<Product> products;
  final double threshold;

  const HighlightParams({
    required this.logoStyle,
    required this.products,
    this.threshold = 0.7,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HighlightParams &&
          runtimeType == other.runtimeType &&
          logoStyle == other.logoStyle &&
          products.length == other.products.length &&
          threshold == other.threshold;

  @override
  int get hashCode =>
      logoStyle.hashCode ^ products.length.hashCode ^ threshold.hashCode;
}

/// Parameters for style mismatch explanation
class MismatchParams {
  final LogoStyle logoStyle;
  final Product product;

  const MismatchParams({required this.logoStyle, required this.product});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MismatchParams &&
          runtimeType == other.runtimeType &&
          logoStyle == other.logoStyle &&
          product.id == other.product.id;

  @override
  int get hashCode => logoStyle.hashCode ^ product.id.hashCode;
}

/// State notifier for managing style matching state
class StyleMatcherNotifier extends StateNotifier<StyleMatcherState> {
  final StyleMatcher _styleMatcher;

  StyleMatcherNotifier(this._styleMatcher) : super(const StyleMatcherState());

  /// Classify logo style from analysis
  Future<void> classifyLogoStyle(LogoAnalysisResult analysis) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = _styleMatcher.classifyStyle(analysis);
      state = state.copyWith(isLoading: false, currentStyleDetection: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Get product recommendations
  Future<void> getProductRecommendations(
    LogoStyle logoStyle,
    List<Product> products,
  ) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final recommendations = await _styleMatcher.getMatchingProducts(
        logoStyle,
        products,
      );
      state = state.copyWith(
        isLoading: false,
        recommendations: recommendations,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Check multi-logo compatibility
  void checkMultiLogoCompatibility(List<LogoStyle> logoStyles) {
    final compatibility = _styleMatcher.checkMultiLogoCompatibility(logoStyles);
    state = state.copyWith(multiLogoCompatibility: compatibility);
  }

  /// Clear state
  void clear() {
    state = const StyleMatcherState();
  }
}

/// State for style matching
class StyleMatcherState {
  final bool isLoading;
  final String? error;
  final StyleDetectionResult? currentStyleDetection;
  final List<ProductRecommendation> recommendations;
  final MultiLogoCompatibility? multiLogoCompatibility;

  const StyleMatcherState({
    this.isLoading = false,
    this.error,
    this.currentStyleDetection,
    this.recommendations = const [],
    this.multiLogoCompatibility,
  });

  StyleMatcherState copyWith({
    bool? isLoading,
    String? error,
    StyleDetectionResult? currentStyleDetection,
    List<ProductRecommendation>? recommendations,
    MultiLogoCompatibility? multiLogoCompatibility,
  }) {
    return StyleMatcherState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentStyleDetection:
          currentStyleDetection ?? this.currentStyleDetection,
      recommendations: recommendations ?? this.recommendations,
      multiLogoCompatibility:
          multiLogoCompatibility ?? this.multiLogoCompatibility,
    );
  }
}

/// Provider for StyleMatcherNotifier
final styleMatcherNotifierProvider =
    StateNotifierProvider<StyleMatcherNotifier, StyleMatcherState>((ref) {
      final styleMatcher = ref.watch(styleMatcherProvider);
      return StyleMatcherNotifier(styleMatcher);
    });
