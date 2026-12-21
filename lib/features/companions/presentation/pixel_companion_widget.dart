import 'package:flutter_catasa/features/companions/domain/companion_models.dart';
import 'package:flutter_catasa/features/companions/presentation/pixel_sprite_matrices.dart';
import 'package:material_ui/material_ui.dart';

/// Crisp pixel-perfect Cozy Companion renderer.
///
/// - Enforces `FilterQuality.none` & `isAntiAlias = false` per Catasa guardrails.
/// - Gently animates 2-frame cozy idle motion without jarring jitter.
/// - Automatically supports drop-in PNG sprites when [CozyCompanion.spriteAssetPrefix]
///   is configured.
class PixelCompanionWidget extends StatefulWidget {
  const PixelCompanionWidget({
    super.key,
    required this.companionId,
    required this.mood,
    this.size = 72,
    this.animate = true,
  });

  final String companionId;
  final CompanionMood mood;
  final double size;
  final bool animate;

  @override
  State<PixelCompanionWidget> createState() => _PixelCompanionWidgetState();
}

class _PixelCompanionWidgetState extends State<PixelCompanionWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant PixelCompanionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final companion = CompanionCatalog.byId(widget.companionId);
    if (companion.spriteAssetPrefix != null) {
      final path = '${companion.spriteAssetPrefix}/${widget.mood.id}.png';
      return Image.asset(
        path,
        width: widget.size,
        height: widget.size,
        filterQuality: FilterQuality.none,
        isAntiAlias: false,
        fit: BoxFit.contain,
      );
    }

    final spec = PixelSpriteMatrices.forCompanion(widget.companionId);
    final overlay = PixelSpriteMatrices.moodOverlay(widget.mood);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final useFrameB = _controller.value >= 0.5;
        final bounceY = widget.mood == CompanionMood.surplus
            ? (useFrameB ? -4.0 : 0.0)
            : 0.0;

        return Transform.translate(
          offset: Offset(0, bounceY),
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _PixelMatrixPainter(
                grid: useFrameB ? spec.frameB : spec.frameA,
                palette: spec.palette,
                overlayGrid: overlay,
                overlayPalette: PixelSpriteMatrices.overlayPalette,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PixelMatrixPainter extends CustomPainter {
  const _PixelMatrixPainter({
    required this.grid,
    required this.palette,
    this.overlayGrid,
    this.overlayPalette = const {},
  });

  final List<String> grid;
  final Map<String, Color> palette;
  final List<String>? overlayGrid;
  final Map<String, Color> overlayPalette;

  @override
  void paint(Canvas canvas, Size size) {
    final rows = grid.length;
    final cols = grid.isNotEmpty ? grid.first.length : 16;
    final pixelSize = (size.width / cols).floorToDouble().clamp(1.0, 64.0);
    final offsetX = ((size.width - (pixelSize * cols)) / 2).floorToDouble();
    final offsetY = ((size.height - (pixelSize * rows)) / 2).floorToDouble();

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = false;

    void drawLayer(List<String> layer, Map<String, Color> colors) {
      for (var r = 0; r < layer.length; r++) {
        final line = layer[r];
        for (var c = 0; c < line.length; c++) {
          final ch = line[c];
          if (ch == '.') continue;
          final color = colors[ch];
          if (color == null) continue;
          paint.color = color;
          canvas.drawRect(
            Rect.fromLTWH(
              offsetX + (c * pixelSize),
              offsetY + (r * pixelSize),
              pixelSize,
              pixelSize,
            ),
            paint,
          );
        }
      }
    }

    drawLayer(grid, palette);
    if (overlayGrid != null) {
      drawLayer(overlayGrid!, overlayPalette);
    }
  }

  @override
  bool shouldRepaint(covariant _PixelMatrixPainter oldDelegate) {
    return oldDelegate.grid != grid ||
        oldDelegate.overlayGrid != overlayGrid ||
        oldDelegate.palette != palette;
  }
}
