import 'package:flutter_catasa/core/theme/app_typography.dart';
import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/core/widgets/bento_card.dart';
import 'package:flutter_catasa/core/widgets/expressive_shapes.dart';
import 'package:material_ui/material_ui.dart';

/// Compact, overflow-proof Bento metric tile using Material Symbols Rounded
/// wrapped inside varied Material 3 Expressive shapes + tabular numerals.
class BentoMetricTile extends StatelessWidget {
  const BentoMetricTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.subtitle,
    this.iconBackgroundColor,
    this.iconColor,
    this.valueColor,
    this.tone = BentoCardTone.surfaceLow,
    this.shape = ExpressiveShape.clover,
    this.spinShape = false,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? subtitle;
  final Color? iconBackgroundColor;
  final Color? iconColor;
  final Color? valueColor;
  final BentoCardTone tone;
  final ExpressiveShape shape;
  final bool spinShape;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BentoCard(
      tone: tone,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ExpressiveShapeBadge(
                shape: shape,
                color: iconBackgroundColor ?? scheme.secondaryContainer,
                size: 38,
                spin: spinShape,
                child: MsIcon(
                  icon,
                  size: 19,
                  filled: true,
                  color: iconColor ?? scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTypography.tabular(
                theme.textTheme.titleLarge?.copyWith(
                  color: valueColor ?? scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              maxLines: 1,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
