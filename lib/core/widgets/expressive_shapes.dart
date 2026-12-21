import 'dart:math' as math;

import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:material_ui/material_ui.dart';

/// 12 Material 3 Expressive / Pixel geometric shapes ported from `github_pixel`.
enum ExpressiveShape {
  cookie,
  sunburst,
  clover,
  flower,
  diamond,
  arch,
  hexagon,
  pentagon,
  octagon,
  squircle,
  pill,
  sparkle,
}

/// Pure geometric path builders centered in [size] for Material 3 Expressive shapes.
class ExpressiveShapePath {
  ExpressiveShapePath._();

  static const List<ExpressiveShape> iconCycle = [
    ExpressiveShape.cookie,
    ExpressiveShape.clover,
    ExpressiveShape.diamond,
    ExpressiveShape.arch,
    ExpressiveShape.sunburst,
    ExpressiveShape.hexagon,
    ExpressiveShape.flower,
    ExpressiveShape.pentagon,
  ];

  static ExpressiveShape forIndex(int index) =>
      iconCycle[index.abs() % iconCycle.length];

  static Path build(ExpressiveShape shape, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(cx, cy);

    switch (shape) {
      case ExpressiveShape.cookie:
        return _scallopedPath(cx, cy, r, lobes: 10, amp: 0.085, steps: 96);
      case ExpressiveShape.sunburst:
        return _scallopedPath(cx, cy, r, lobes: 14, amp: 0.075, steps: 112);
      case ExpressiveShape.clover:
        return _scallopedPath(
          cx,
          cy,
          r,
          lobes: 4,
          amp: 0.16,
          steps: 80,
          rot: math.pi / 4,
        );
      case ExpressiveShape.flower:
        return _scallopedPath(cx, cy, r, lobes: 6, amp: 0.125, steps: 88);
      case ExpressiveShape.diamond:
        return _roundedPolyPath(cx, cy, r * 1.02, sides: 4, cornerR: r * 0.36, rot: 0);
      case ExpressiveShape.hexagon:
        return _roundedPolyPath(cx, cy, r * 1.02, sides: 6, cornerR: r * 0.34, rot: 0);
      case ExpressiveShape.pentagon:
        return _roundedPolyPath(
          cx,
          cy,
          r * 1.04,
          sides: 5,
          cornerR: r * 0.36,
          rot: -math.pi / 2,
        );
      case ExpressiveShape.octagon:
        return _roundedPolyPath(
          cx,
          cy,
          r * 1.01,
          sides: 8,
          cornerR: r * 0.26,
          rot: math.pi / 8,
        );
      case ExpressiveShape.arch:
        return _archPath(cx, cy, r * 1.82, r * 1.92, r * 0.34);
      case ExpressiveShape.squircle:
        return Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(cx, cy),
                width: r * 1.86,
                height: r * 1.86,
              ),
              Radius.circular(r * 0.56),
            ),
          );
      case ExpressiveShape.pill:
        return Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(cx, cy),
                width: size.width,
                height: size.height * 0.72,
              ),
              Radius.circular(r),
            ),
          );
      case ExpressiveShape.sparkle:
        return _sparklePath(cx, cy, r);
    }
  }

  static Path _scallopedPath(
    double cx,
    double cy,
    double r, {
    required int lobes,
    required double amp,
    required int steps,
    double rot = 0,
  }) {
    final path = Path();
    for (var i = 0; i < steps; i++) {
      final t = (i / steps) * math.pi * 2;
      final rad = r * (1 - amp) + r * amp * math.cos(lobes * (t - rot));
      final x = cx + rad * math.cos(t);
      final y = cy + rad * math.sin(t);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  static Path _roundedPolyPath(
    double cx,
    double cy,
    double r, {
    required int sides,
    required double cornerR,
    required double rot,
  }) {
    final verts = <Offset>[
      for (var i = 0; i < sides; i++)
        Offset(
          cx + r * math.cos(rot + (i / sides) * math.pi * 2),
          cy + r * math.sin(rot + (i / sides) * math.pi * 2),
        ),
    ];

    final path = Path();
    for (var i = 0; i < sides; i++) {
      final prev = verts[(i - 1 + sides) % sides];
      final curr = verts[i];
      final next = verts[(i + 1) % sides];
      final v1 = prev - curr;
      final v2 = next - curr;
      final l1 = v1.distance;
      final l2 = v2.distance;
      final cr = math.min(cornerR, math.min(l1 * 0.46, l2 * 0.46));
      final p1 = curr + (v1 / l1) * cr;
      final p2 = curr + (v2 / l2) * cr;
      if (i == 0) {
        path.moveTo(p1.dx, p1.dy);
      } else {
        path.lineTo(p1.dx, p1.dy);
      }
      path.quadraticBezierTo(curr.dx, curr.dy, p2.dx, p2.dy);
    }
    path.close();
    return path;
  }

  static Path _archPath(
    double cx,
    double cy,
    double w,
    double h,
    double bottomR,
  ) {
    final x0 = cx - w / 2;
    final y0 = cy - h / 2;
    final x1 = cx + w / 2;
    final y1 = cy + h / 2;
    final topR = math.min(w / 2, h - bottomR);

    return Path()
      ..moveTo(x0, y0 + topR)
      ..arcToPoint(
        Offset(x1, y0 + topR),
        radius: Radius.circular(topR),
        clockwise: true,
      )
      ..lineTo(x1, y1 - bottomR)
      ..quadraticBezierTo(x1, y1, x1 - bottomR, y1)
      ..lineTo(x0 + bottomR, y1)
      ..quadraticBezierTo(x0, y1, x0, y1 - bottomR)
      ..close();
  }

  static Path _sparklePath(double cx, double cy, double r) {
    final q = r * 0.19;
    return Path()
      ..moveTo(cx, cy - r)
      ..cubicTo(cx + q, cy - q, cx + q, cy - q, cx + r, cy)
      ..cubicTo(cx + q, cy + q, cx + q, cy + q, cx, cy + r)
      ..cubicTo(cx - q, cy + q, cx - q, cy + q, cx - r, cy)
      ..cubicTo(cx - q, cy - q, cx - q, cy - q, cx, cy - r)
      ..close();
  }
}

class ExpressiveShapeClipper extends CustomClipper<Path> {
  const ExpressiveShapeClipper(this.shape);

  final ExpressiveShape shape;

  @override
  Path getClip(Size size) => ExpressiveShapePath.build(shape, size);

  @override
  bool shouldReclip(covariant ExpressiveShapeClipper oldClipper) =>
      oldClipper.shape != shape;
}

/// Renders a child centered inside any Material 3 Expressive shape, with optional
/// smooth continuous rotation (keeping the child upright — Pixel/Caelestia signature).
class ExpressiveShapeBadge extends StatefulWidget {
  const ExpressiveShapeBadge({
    super.key,
    required this.shape,
    required this.color,
    this.size = 44,
    this.child,
    this.spin = false,
    this.spinDuration = const Duration(seconds: 26),
    this.borderColor,
    this.borderWidth = 0,
  });

  final ExpressiveShape shape;
  final Color color;
  final double size;
  final Widget? child;
  final bool spin;
  final Duration spinDuration;
  final Color? borderColor;
  final double borderWidth;

  @override
  State<ExpressiveShapeBadge> createState() => _ExpressiveShapeBadgeState();
}

class _ExpressiveShapeBadgeState extends State<ExpressiveShapeBadge>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.spin) {
      _controller = AnimationController(
        vsync: this,
        duration: widget.spinDuration,
      )..repeat();
    }
  }

  @override
  void didUpdateWidget(covariant ExpressiveShapeBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.spin && _controller == null) {
      _controller = AnimationController(
        vsync: this,
        duration: widget.spinDuration,
      )..repeat();
    } else if (!widget.spin && _controller != null) {
      _controller?.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shapePaint = CustomPaint(
      size: Size.square(widget.size),
      painter: _ExpressiveShapePainter(
        shape: widget.shape,
        color: widget.color,
        borderColor: widget.borderColor,
        borderWidth: widget.borderWidth,
      ),
    );

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_controller != null)
            RotationTransition(turns: _controller!, child: shapePaint)
          else
            shapePaint,
          if (widget.child != null) widget.child!,
        ],
      ),
    );
  }
}

class _ExpressiveShapePainter extends CustomPainter {
  const _ExpressiveShapePainter({
    required this.shape,
    required this.color,
    this.borderColor,
    this.borderWidth = 0,
  });

  final ExpressiveShape shape;
  final Color color;
  final Color? borderColor;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final path = ExpressiveShapePath.build(shape, size);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
    if (borderColor != null && borderWidth > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..color = borderColor!
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth
          ..isAntiAlias = true,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ExpressiveShapePainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.color != color ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.borderWidth != borderWidth;
}

/// Animated dual-wave liquid gauge clipped to any Material 3 Expressive shape.
/// Ported from `liquidShape()` in `github_pixel/js/widgets.js`.
class ExpressiveLiquidGauge extends StatefulWidget {
  const ExpressiveLiquidGauge({
    super.key,
    required this.shape,
    required this.percent,
    required this.fillColor,
    required this.backgroundColor,
    this.size = 64,
    this.child,
    this.animate = true,
  });

  final ExpressiveShape shape;
  final double percent;
  final Color fillColor;
  final Color backgroundColor;
  final double size;
  final Widget? child;
  final bool animate;

  @override
  State<ExpressiveLiquidGauge> createState() => _ExpressiveLiquidGaugeState();
}

class _ExpressiveLiquidGaugeState extends State<ExpressiveLiquidGauge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    );
    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                size: Size.square(widget.size),
                painter: _LiquidShapePainter(
                  shape: widget.shape,
                  percent: widget.percent.clamp(0.08, 0.96),
                  phase: _controller.value * math.pi * 2,
                  fillColor: widget.fillColor,
                  backgroundColor: widget.backgroundColor,
                ),
              );
            },
          ),
          if (widget.child != null) widget.child!,
        ],
      ),
    );
  }
}

class _LiquidShapePainter extends CustomPainter {
  const _LiquidShapePainter({
    required this.shape,
    required this.percent,
    required this.phase,
    required this.fillColor,
    required this.backgroundColor,
  });

  final ExpressiveShape shape;
  final double percent;
  final double phase;
  final Color fillColor;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final clipPath = ExpressiveShapePath.build(shape, size);
    canvas.drawPath(
      clipPath,
      Paint()
        ..color = backgroundColor
        ..style = PaintingStyle.fill,
    );

    canvas.save();
    canvas.clipPath(clipPath);

    final topY = size.height * (1 - percent);
    final amp = math.max(2.0, size.height * 0.055);

    void drawWave(double shiftPhase, double yOffset, double opacity) {
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width; x += 3) {
        final t = (x / size.width) * math.pi * 2 + shiftPhase;
        final y = topY + yOffset + math.sin(t) * amp;
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..color = fillColor.withValues(alpha: opacity)
          ..style = PaintingStyle.fill,
      );
    }

    drawWave(phase + 1.4, 2.0, 0.34);
    drawWave(phase, 0.0, 0.85);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LiquidShapePainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.percent != percent ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.shape != shape;
}

/// Material 3 Expressive flowing wavy progress bar ported from `github_pixel`.
class ExpressiveWavyProgressBar extends StatefulWidget {
  const ExpressiveWavyProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.trackColor,
    this.height = 14,
    this.showThumb = true,
    this.animate = true,
  });

  final double value;
  final Color color;
  final Color? trackColor;
  final double height;
  final bool showThumb;
  final bool animate;

  @override
  State<ExpressiveWavyProgressBar> createState() =>
      _ExpressiveWavyProgressBarState();
}

class _ExpressiveWavyProgressBarState extends State<ExpressiveWavyProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final effectiveTrack = widget.trackColor ??
        scheme.surfaceContainerHighest.withValues(alpha: 0.85);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: widget.value.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return SizedBox(
          height: widget.height,
          width: double.infinity,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _WavyBarPainter(
                  value: animatedValue,
                  phase: _controller.value * math.pi * 2,
                  color: widget.color,
                  trackColor: effectiveTrack,
                  showThumb: widget.showThumb,
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _WavyBarPainter extends CustomPainter {
  const _WavyBarPainter({
    required this.value,
    required this.phase,
    required this.color,
    required this.trackColor,
    required this.showThumb,
  });

  final double value;
  final double phase;
  final Color color;
  final Color trackColor;
  final bool showThumb;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final strokeW = math.max(3.2, size.height * 0.28);
    final amp = math.max(2.0, (size.height - strokeW) * 0.34);
    const waveLen = 22.0;

    final splitX = size.width * value;
    final gap = showThumb ? 7.0 : 4.0;
    final activeEnd = math.max(0.0, splitX - gap);
    final trackStart = math.min(size.width, splitX + gap);

    // Inactive straight pill track
    if (size.width - trackStart > 2) {
      canvas.drawLine(
        Offset(trackStart, cy),
        Offset(size.width - strokeW / 2, cy),
        Paint()
          ..color = trackColor
          ..strokeWidth = strokeW
          ..strokeCap = StrokeCap.round,
      );
    }

    // Active flowing sine-wave path
    if (activeEnd > 2) {
      final path = Path();
      final startX = strokeW / 2;
      for (var x = startX; x <= activeEnd; x += 2.0) {
        final y = cy + math.sin((x / waveLen) * math.pi * 2 - phase) * amp;
        if (x == startX) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeW
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Vertical pill thumb (signature M3 Expressive slider/progress handle)
    if (showThumb && value > 0.02 && value < 0.99) {
      final thumbW = math.max(3.6, strokeW * 1.05);
      final thumbH = size.height * 0.92;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(splitX.clamp(thumbW, size.width - thumbW), cy),
            width: thumbW,
            height: thumbH,
          ),
          Radius.circular(thumbW),
        ),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavyBarPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.phase != phase ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
}

/// Android Material You 3-slice conic color swatch (primary / tertiary / secondary).
class ConicPaletteSwatch extends StatelessWidget {
  const ConicPaletteSwatch({
    super.key,
    required this.seedColor,
    required this.variant,
    required this.brightness,
    this.size = 34,
    this.selected = false,
  });

  final Color seedColor;
  final DynamicSchemeVariant variant;
  final Brightness brightness;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final preview = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
      dynamicSchemeVariant: variant,
    );

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipPath(
            clipper: const ExpressiveShapeClipper(ExpressiveShape.cookie),
            child: CustomPaint(
              size: Size.square(size),
              painter: _ConicSwatchPainter(
                primary: preview.primary,
                secondary: preview.secondaryContainer,
                tertiary: preview.tertiary,
              ),
            ),
          ),
          if (selected)
            Container(
              width: size * 0.52,
              height: size * 0.52,
              decoration: BoxDecoration(
                color: preview.surface,
                shape: BoxShape.circle,
              ),
              child: MsIcon(
                AppSymbols.check,
                size: size * 0.34,
                color: preview.primary,
                weight: 700,
              ),
            ),
        ],
      ),
    );
  }
}

class _ConicSwatchPainter extends CustomPainter {
  const _ConicSwatchPainter({
    required this.primary,
    required this.secondary,
    required this.tertiary,
  });

  final Color primary;
  final Color secondary;
  final Color tertiary;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Top half: primary
    canvas.drawArc(rect, -math.pi, math.pi, true, Paint()..color = primary);
    // Bottom-right: tertiary
    canvas.drawArc(rect, 0, math.pi / 2, true, Paint()..color = tertiary);
    // Bottom-left: secondaryContainer
    canvas.drawArc(rect, math.pi / 2, math.pi / 2, true, Paint()..color = secondary);
  }

  @override
  bool shouldRepaint(covariant _ConicSwatchPainter oldDelegate) =>
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary ||
      oldDelegate.tertiary != tertiary;
}
