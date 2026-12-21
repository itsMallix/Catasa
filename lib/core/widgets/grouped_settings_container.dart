import 'package:flutter_catasa/core/theme/semantic_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Google Pixel / LineageOS grouped rounded settings list container:
/// outer radius 24dp, inner adjacent item radius 4dp, 2dp cozy gap.
class GroupedSettingsContainer extends StatelessWidget {
  const GroupedSettingsContainer({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 2.5),
          Material(
            color: scheme.surfaceContainerLow,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: _radiusForIndex(i, children.length),
              side: semantic.isAmoled
                  ? BorderSide(color: semantic.amoledBorder, width: 1)
                  : BorderSide.none,
            ),
            child: children[i],
          ),
        ],
      ],
    );
  }

  BorderRadius _radiusForIndex(int index, int length) {
    if (length == 1) return BorderRadius.circular(24);
    if (index == 0) {
      return const BorderRadius.vertical(
        top: Radius.circular(24),
        bottom: Radius.circular(6),
      );
    }
    if (index == length - 1) {
      return const BorderRadius.vertical(
        top: Radius.circular(6),
        bottom: Radius.circular(24),
      );
    }
    return BorderRadius.circular(6);
  }
}
