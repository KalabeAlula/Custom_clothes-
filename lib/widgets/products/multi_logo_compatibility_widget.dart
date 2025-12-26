import 'package:flutter/material.dart';
import '../../model/style_match_result.dart';
import '../../model/logo_analysis_result.dart';

/// Widget to display multi-logo compatibility status
class MultiLogoCompatibilityWidget extends StatelessWidget {
  final MultiLogoCompatibility compatibility;
  final VoidCallback? onViewRecommendations;

  const MultiLogoCompatibilityWidget({
    super.key,
    required this.compatibility,
    this.onViewRecommendations,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(theme),
            const SizedBox(height: 16),
            _buildCompatibilityScore(theme),
            const SizedBox(height: 12),
            _buildExplanation(theme),
            if (compatibility.concerns.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildConcerns(theme),
            ],
            if (compatibility.recommendedProductStyles.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildRecommendedStyles(theme),
            ],
            if (onViewRecommendations != null) ...[
              const SizedBox(height: 16),
              _buildActions(theme),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _getStatusColor().withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            compatibility.areCompatible
                ? Icons.check_circle_outline
                : Icons.warning_amber_outlined,
            color: _getStatusColor(),
            size: 28,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Multi-Logo Compatibility',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${compatibility.logoStyles.length} logos analyzed',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompatibilityScore(ThemeData theme) {
    final score = compatibility.compatibilityScore;
    final percentage = (score * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Compatibility Score',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '$percentage%',
              style: theme.textTheme.titleMedium?.copyWith(
                color: _getStatusColor(),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: score,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(_getStatusColor()),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildExplanation(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              compatibility.explanation,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConcerns(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Concerns',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ...compatibility.concerns.map(
          (concern) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber, size: 16, color: Colors.orange[700]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(concern, style: theme.textTheme.bodySmall),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendedStyles(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recommended Product Styles',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              compatibility.recommendedProductStyles.map((style) {
                return Chip(
                  label: Text(
                    style.displayName,
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: theme.colorScheme.primaryContainer,
                  labelStyle: TextStyle(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget _buildActions(ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onViewRecommendations,
        icon: const Icon(Icons.recommend, size: 18),
        label: const Text('View Recommended Products'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Color _getStatusColor() {
    if (compatibility.compatibilityScore >= 0.7) return Colors.green;
    if (compatibility.compatibilityScore >= 0.5) return Colors.orange;
    return Colors.red;
  }
}

/// Compact badge showing multi-logo compatibility status
class MultiLogoCompatibilityBadge extends StatelessWidget {
  final MultiLogoCompatibility compatibility;
  final VoidCallback? onTap;

  const MultiLogoCompatibilityBadge({
    super.key,
    required this.compatibility,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getStatusColor();

    return Tooltip(
      message: compatibility.explanation,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                compatibility.areCompatible
                    ? Icons.check_circle
                    : Icons.warning,
                size: 16,
                color: color,
              ),
              const SizedBox(width: 6),
              Text(
                '${compatibility.logoStyles.length} Logos',
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor() {
    if (compatibility.compatibilityScore >= 0.7) return Colors.green;
    if (compatibility.compatibilityScore >= 0.5) return Colors.orange;
    return Colors.red;
  }
}

/// Widget showing logo styles being compared
class LogoStylesDisplay extends StatelessWidget {
  final List<LogoStyle> logoStyles;

  const LogoStylesDisplay({super.key, required this.logoStyles});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children:
          logoStyles.map((style) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getStyleIcon(style),
                    size: 16,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    style.displayName,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }

  IconData _getStyleIcon(LogoStyle style) {
    switch (style) {
      case LogoStyle.minimalist:
        return Icons.crop_square;
      case LogoStyle.vintage:
        return Icons.history;
      case LogoStyle.corporate:
        return Icons.business;
      case LogoStyle.artistic:
        return Icons.palette;
      case LogoStyle.geometric:
        return Icons.hexagon_outlined;
      case LogoStyle.handwritten:
        return Icons.edit;
      case LogoStyle.modern:
        return Icons.auto_awesome;
      case LogoStyle.classic:
        return Icons.star_outline;
      case LogoStyle.unknown:
        return Icons.help_outline;
    }
  }
}
