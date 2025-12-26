import 'package:flutter/material.dart';
import '../../model/style_match_result.dart';

/// Widget to display style mismatch explanation
class StyleMismatchWidget extends StatelessWidget {
  final StyleMismatchExplanation mismatch;
  final VoidCallback? onDismiss;
  final VoidCallback? onViewAlternatives;

  const StyleMismatchWidget({
    super.key,
    required this.mismatch,
    this.onDismiss,
    this.onViewAlternatives,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final severityColor = _getSeverityColor(mismatch.mismatchSeverity);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: severityColor.withOpacity(0.5), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(theme, severityColor),
            const SizedBox(height: 12),
            _buildReason(theme),
            const SizedBox(height: 12),
            _buildSuggestion(theme),
            if (onViewAlternatives != null) ...[
              const SizedBox(height: 16),
              _buildActions(theme),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, Color severityColor) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: severityColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getSeverityIcon(mismatch.mismatchSeverity),
            color: severityColor,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Style Mismatch',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${mismatch.logoStyle.displayName} logo on ${mismatch.productStyle.displayName} product',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
        if (onDismiss != null)
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: onDismiss,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
      ],
    );
  }

  Widget _buildReason(ThemeData theme) {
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
            child: Text(mismatch.reason, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestion(ThemeData theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.lightbulb_outline, size: 18, color: Colors.amber[700]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            mismatch.suggestion,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActions(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton.icon(
          onPressed: onViewAlternatives,
          icon: const Icon(Icons.explore, size: 18),
          label: const Text('View Alternatives'),
        ),
      ],
    );
  }

  Color _getSeverityColor(double severity) {
    if (severity >= 0.7) return Colors.red;
    if (severity >= 0.4) return Colors.orange;
    return Colors.amber;
  }

  IconData _getSeverityIcon(double severity) {
    if (severity >= 0.7) return Icons.warning;
    if (severity >= 0.4) return Icons.info;
    return Icons.tips_and_updates;
  }
}

/// Compact version of style mismatch indicator
class StyleMismatchIndicator extends StatelessWidget {
  final double mismatchSeverity;
  final String? tooltip;
  final VoidCallback? onTap;

  const StyleMismatchIndicator({
    super.key,
    required this.mismatchSeverity,
    this.tooltip,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (mismatchSeverity < 0.3) return const SizedBox.shrink();

    final color = _getSeverityColor(mismatchSeverity);

    return Tooltip(
      message: tooltip ?? 'Style mismatch detected',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                mismatchSeverity >= 0.7 ? Icons.warning : Icons.info_outline,
                size: 14,
                color: color,
              ),
              const SizedBox(width: 4),
              Text(
                _getSeverityLabel(mismatchSeverity),
                style: TextStyle(
                  fontSize: 11,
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

  Color _getSeverityColor(double severity) {
    if (severity >= 0.7) return Colors.red;
    if (severity >= 0.4) return Colors.orange;
    return Colors.amber;
  }

  String _getSeverityLabel(double severity) {
    if (severity >= 0.7) return 'Poor Match';
    if (severity >= 0.4) return 'Fair Match';
    return 'Consider';
  }
}
