import 'package:material_ui/material_ui.dart';

/// Smooth, pill-capped Material 3 Expressive linear progress bar.
class CozyProgressBar extends StatelessWidget {
  const CozyProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.trackColor,
    this.height = 10,
  });

  final double value;
  final Color color;
  final Color? trackColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final clamped = value.clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                Container(
                  color: trackColor ??
                      scheme.surfaceContainerHighest.withValues(alpha: 0.8),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  width: constraints.maxWidth * clamped,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(height),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
