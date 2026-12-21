import 'package:flutter/services.dart';
import 'package:flutter_catasa/core/theme/semantic_colors.dart';
import 'package:material_ui/material_ui.dart';

enum BentoCardTone {
  surfaceLow,
  surface,
  surfaceHigh,
  primaryContainer,
  secondaryContainer,
  tertiaryContainer,
  recovery,
}

/// Core Cozy Bento container with consistent 24dp/28dp radius, tonal surface
/// elevation, gentle AMOLED hairline outline, and soft M3 ripple.
class BentoCard extends StatelessWidget {
  const BentoCard({
    super.key,
    required this.child,
    this.tone = BentoCardTone.surfaceLow,
    this.padding = const EdgeInsets.all(18),
    this.radius = 24,
    this.onTap,
    this.onLongPress,
    this.borderColor,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final BentoCardTone tone;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? borderColor;
  final Clip clipBehavior;

  Color _resolveColor(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;
    switch (tone) {
      case BentoCardTone.surfaceLow:
        return scheme.surfaceContainerLow;
      case BentoCardTone.surface:
        return scheme.surfaceContainer;
      case BentoCardTone.surfaceHigh:
        return scheme.surfaceContainerHigh;
      case BentoCardTone.primaryContainer:
        return scheme.primaryContainer;
      case BentoCardTone.secondaryContainer:
        return scheme.secondaryContainer;
      case BentoCardTone.tertiaryContainer:
        return scheme.tertiaryContainer;
      case BentoCardTone.recovery:
        return semantic.recoveryBanner;
    }
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final bg = _resolveColor(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: borderColor != null
          ? BorderSide(color: borderColor!, width: 1.2)
          : (semantic.isAmoled
              ? BorderSide(color: semantic.amoledBorder, width: 1)
              : BorderSide.none),
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      decoration: ShapeDecoration(
        color: bg,
        shape: shape,
      ),
      clipBehavior: clipBehavior,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap!();
                },
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(radius),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}
