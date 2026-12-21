import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Rich illustrated, subtly animated cozy pixel-art habitat diorama rendered
/// inside the character banner and Reward Vault preview cards.
///
/// Supports 4 distinct habitats:
/// - `kamar_hangat`: Wooden cozy room, framed sky/moon window, glowing bedside lamp, bookshelf, potted fern & rug.
/// - `kedai_kopi`: Cozy café interior, wide rain window with animated raindrops, hanging pendant lights, steaming coffee cup.
/// - `taman_piknik`: Layered sunlit hills, checkered picnic blanket, pixel tree, blooming flowers & drifting clouds.
/// - `atap_berbintang`: Twilight rooftop parapet, glowing distant city skyline, hanging fairy lights, moon & fireflies.
class CozyHabitatSceneWidget extends StatefulWidget {
  const CozyHabitatSceneWidget({
    super.key,
    required this.habitatId,
    this.child,
    this.animate = true,
    this.height,
    this.borderRadius = 22,
  });

  final String habitatId;
  final Widget? child;
  final bool animate;
  final double? height;
  final double borderRadius;

  @override
  State<CozyHabitatSceneWidget> createState() => _CozyHabitatSceneWidgetState();
}

class _CozyHabitatSceneWidgetState extends State<CozyHabitatSceneWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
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
    final isDark = scheme.brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: _CozyHabitatDioramaPainter(
                habitatId: widget.habitatId,
                isDark: isDark,
                t: _controller.value,
                primary: scheme.primary,
                secondaryContainer: scheme.secondaryContainer,
              ),
              child: child,
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

class _CozyHabitatDioramaPainter extends CustomPainter {
  const _CozyHabitatDioramaPainter({
    required this.habitatId,
    required this.isDark,
    required this.t,
    required this.primary,
    required this.secondaryContainer,
  });

  final String habitatId;
  final bool isDark;
  final double t;
  final Color primary;
  final Color secondaryContainer;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = false;

    const px = 4.0;
    void rect(double x, double y, double w, double h, Color color) {
      paint.color = color;
      canvas.drawRect(
        Rect.fromLTWH(
          (x / px).floorToDouble() * px,
          (y / px).floorToDouble() * px,
          math.max(px, (w / px).roundToDouble() * px),
          math.max(px, (h / px).roundToDouble() * px),
        ),
        paint,
      );
    }

    switch (habitatId) {
      case 'kedai_kopi':
        _paintCafeRain(rect, size, px);
      case 'taman_piknik':
        _paintPicnicMeadow(rect, size, px);
      case 'atap_berbintang':
        _paintStarryRooftop(rect, size, px);
      case 'kamar_hangat':
      default:
        _paintCozyRoom(rect, size, px);
    }
  }

  /// 1) Kamar Hangat: Wooden bedroom wall, sky/moon window, bookshelf, glowing lamp, fern & woven rug.
  void _paintCozyRoom(
    void Function(double, double, double, double, Color) rect,
    Size size,
    double px,
  ) {
    final wall = isDark ? const Color(0xFF28222D) : const Color(0xFFF6EAD7);
    final wallStripe = isDark ? const Color(0xFF2E2735) : const Color(0xFFEFDFC7);
    final woodFloor = isDark ? const Color(0xFF473326) : const Color(0xFFC99A6B);
    final woodDark = isDark ? const Color(0xFF332319) : const Color(0xFFA7784C);
    final floorY = size.height - px * 6;

    // Wall backdrop + subtle cozy wallpaper stripes
    rect(0, 0, size.width, floorY, wall);
    for (var x = 0.0; x < size.width; x += px * 6) {
      rect(x, 0, px * 2, floorY, wallStripe);
    }

    // Framed Window (right-center)
    final winW = math.min(size.width * 0.34, 112.0);
    final winH = math.max(px * 9, floorY - px * 6);
    final winX = size.width - winW - px * 4;
    final winY = px * 2;
    final sky = isDark ? const Color(0xFF19223B) : const Color(0xFFAEE0F8);
    final frame = isDark ? const Color(0xFF6B4C3B) : const Color(0xFF9C6D46);

    rect(winX - px, winY - px, winW + px * 2, winH + px * 2, frame);
    rect(winX, winY, winW, winH, sky);

    if (isDark) {
      // Crescent moon & twinkling stars inside window
      final glow = (math.sin(t * math.pi * 2) * 0.5 + 0.5);
      rect(winX + winW - px * 5, winY + px * 2, px * 2, px * 2, const Color(0xFFFFE594));
      rect(winX + winW - px * 4, winY + px * 2, px, px, sky);
      rect(
        winX + px * 3,
        winY + px * 2,
        px,
        px,
        const Color(0xFFFFF5D0).withValues(alpha: 0.4 + glow * 0.6),
      );
      rect(
        winX + px * 8,
        winY + px * 5,
        px,
        px,
        const Color(0xFFFFF5D0).withValues(alpha: 1.0 - glow * 0.5),
      );
    } else {
      // Sun & gently drifting pixel cloud inside window
      final drift = ((t * winW * 0.35) % (winW * 0.55));
      rect(winX + winW - px * 5, winY + px * 2, px * 3, px * 3, const Color(0xFFFFDA6B));
      rect(winX + px + drift, winY + px * 4, px * 5, px * 2, const Color(0xFFFFFFFF));
      rect(winX + px * 2 + drift, winY + px * 3, px * 3, px, const Color(0xFFFFFFFF));
    }

    // Window cross-bar mullions + windowsill
    rect(winX + winW / 2 - px * 0.5, winY, px, winH, frame);
    rect(winX, winY + winH / 2, winW, px, frame);
    rect(winX - px * 2, winY + winH + px, winW + px * 4, px * 1.5, woodDark);

    // Warm bedside lamp & gentle flickering light cone (left-back)
    final lampX = px * 4;
    final lampY = floorY - px * 9;
    final pulse = 0.14 + (math.sin(t * math.pi * 2) * 0.05);
    rect(
      lampX - px * 2,
      lampY - px,
      px * 9,
      px * 9,
      const Color(0xFFFFCC66).withValues(alpha: pulse),
    );
    rect(lampX + px, lampY, px * 3, px * 3, const Color(0xFFFFD885)); // shade
    rect(lampX + px * 2, lampY + px * 3, px, px * 3, woodDark); // stem
    rect(lampX + px, lampY + px * 6, px * 3, px, woodDark); // base

    // Cozy wall shelf + colorful books (top left)
    rect(px * 3, px * 5, px * 13, px, woodDark);
    rect(px * 4, px * 2, px * 2, px * 3, const Color(0xFFD96B6B));
    rect(px * 6, px * 2.5, px * 2, px * 2.5, const Color(0xFF5D9B7E));
    rect(px * 8, px * 2, px * 2, px * 3, const Color(0xFFE8B454));
    // Tiny potted plant on shelf
    rect(px * 12, px * 3.5, px * 2.5, px * 1.5, const Color(0xFFC7734B));
    rect(px * 12, px * 2, px * 2.5, px * 1.5, const Color(0xFF59A869));

    // Baseboard & wooden floorboards
    rect(0, floorY - px, size.width, px, woodDark);
    rect(0, floorY, size.width, size.height - floorY, woodFloor);
    for (var x = px * 4; x < size.width; x += px * 10) {
      rect(x, floorY + px * 2, px * 5, px, woodDark.withValues(alpha: 0.45));
    }

    // Soft cozy woven rug under companion
    rect(px * 5, floorY + px, px * 22, px * 4, const Color(0xFFD98A6C));
    rect(px * 7, floorY + px * 2, px * 18, px * 2, const Color(0xFFF6DFC1));
  }

  /// 2) Kedai Kopi Hujan: Warm café window, falling pixel rain, pendant lights & steaming coffee.
  void _paintCafeRain(
    void Function(double, double, double, double, Color) rect,
    Size size,
    double px,
  ) {
    final wall = isDark ? const Color(0xFF231D1A) : const Color(0xFF4A372D);
    final counterY = size.height - px * 6;
    final glass = isDark ? const Color(0xFF1A2838) : const Color(0xFF56748F);
    final frame = const Color(0xFF32231C);

    rect(0, 0, size.width, counterY, wall);

    // Wide café rain window
    final winX = px * 4;
    final winY = px * 2;
    final winW = size.width - px * 8;
    final winH = math.max(px * 10, counterY - px * 4);
    rect(winX - px, winY - px, winW + px * 2, winH + px * 2, frame);
    rect(winX, winY, winW, winH, glass);

    // Distant warm streetlights outside rain window
    rect(winX + winW * 0.25, winY + winH - px * 5, px * 3, px * 3, const Color(0xFFFFC966).withValues(alpha: 0.35));
    rect(winX + winW * 0.72, winY + winH - px * 6, px * 4, px * 4, const Color(0xFFFFB266).withValues(alpha: 0.32));

    // Animated falling pixel raindrops
    final rainColor = const Color(0xFFBBE3FF).withValues(alpha: 0.55);
    for (var i = 0; i < 12; i++) {
      final rx = winX + ((i * 29.0) % (winW - px * 2)) + px;
      final progress = (t + (i * 0.17)) % 1.0;
      final ry = winY + progress * (winH - px * 3);
      rect(rx, ry, px * 0.75, px * 2.2, rainColor);
    }

    // Window divider
    rect(winX + winW * 0.5, winY, px, winH, frame);

    // Hanging warm café pendant lights
    for (final ratio in const [0.24, 0.76]) {
      final lx = size.width * ratio;
      rect(lx, 0, px, px * 3, frame);
      rect(lx - px * 2, px * 3, px * 5, px * 2, const Color(0xFFD9954E));
      rect(
        lx - px * 3,
        px * 5,
        px * 7,
        px * 4,
        const Color(0xFFFFD878).withValues(alpha: 0.22),
      );
    }

    // Wooden café counter
    rect(0, counterY - px, size.width, px, const Color(0xFF6B4834));
    rect(0, counterY, size.width, size.height - counterY, const Color(0xFF8C5E42));

    // Steaming coffee mug on right side of counter
    final mugX = size.width - px * 11;
    final mugY = counterY - px * 4;
    rect(mugX, mugY, px * 4, px * 3, const Color(0xFFF7EFE4));
    rect(mugX + px * 4, mugY + px, px, px, const Color(0xFFF7EFE4));
    final steamShift = ((t * px * 3) % (px * 3));
    rect(
      mugX + px,
      mugY - px * 2 - steamShift * 0.6,
      px,
      px * 1.5,
      const Color(0xFFFFFFFF).withValues(alpha: 0.55),
    );
    rect(
      mugX + px * 2.5,
      mugY - px * 3 - steamShift * 0.4,
      px,
      px * 1.5,
      const Color(0xFFFFFFFF).withValues(alpha: 0.4),
    );
  }

  /// 3) Taman Piknik: Sunny/dusk layered hills, drifting clouds, wildflowers & checkered picnic blanket.
  void _paintPicnicMeadow(
    void Function(double, double, double, double, Color) rect,
    Size size,
    double px,
  ) {
    final skyTop = isDark ? const Color(0xFF1F2B47) : const Color(0xFF9EDBF7);
    final skyBot = isDark ? const Color(0xFF2D3C5E) : const Color(0xFFD2F1FF);
    final hillBack = isDark ? const Color(0xFF24493A) : const Color(0xFF7BC47F);
    final hillFront = isDark ? const Color(0xFF2E5C45) : const Color(0xFF5FA868);
    final grassY = size.height - px * 7;

    rect(0, 0, size.width, grassY * 0.55, skyTop);
    rect(0, grassY * 0.55, size.width, grassY * 0.5, skyBot);

    // Sun or Moon + drifting pixel clouds
    if (isDark) {
      rect(size.width - px * 9, px * 2, px * 4, px * 4, const Color(0xFFFFE7A3));
    } else {
      rect(size.width - px * 9, px * 2, px * 4, px * 4, const Color(0xFFFFDC6A));
    }
    final cloudShift = (t * size.width * 0.35) % (size.width + px * 16);
    final cx1 = cloudShift - px * 8;
    rect(cx1 + px * 2, px * 3, px * 6, px * 2, const Color(0xFFFFFFFF).withValues(alpha: isDark ? 0.25 : 0.85));
    rect(cx1, px * 4, px * 10, px * 2, const Color(0xFFFFFFFF).withValues(alpha: isDark ? 0.2 : 0.85));

    // Rolling pixel hills
    rect(0, grassY - px * 3, size.width * 0.55, px * 4, hillBack);
    rect(size.width * 0.45, grassY - px * 4, size.width * 0.6, px * 5, hillBack);
    rect(0, grassY, size.width, size.height - grassY, hillFront);

    // Cute pixel tree on far right
    final tx = size.width - px * 11;
    rect(tx + px * 2, grassY - px * 6, px * 2, px * 6, const Color(0xFF7E5538));
    rect(tx, grassY - px * 11, px * 6, px * 5, isDark ? const Color(0xFF1F5A3F) : const Color(0xFF438C52));
    rect(tx + px, grassY - px * 13, px * 4, px * 2, isDark ? const Color(0xFF2B704F) : const Color(0xFF58A666));

    // Checkered picnic blanket under companion
    final bx = px * 4;
    final by = grassY + px;
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 12; c++) {
        final isRed = (r + c).isEven;
        rect(
          bx + c * px * 2,
          by + r * px,
          px * 2,
          px,
          isRed ? const Color(0xFFE06D68) : const Color(0xFFFFF3E2),
        );
      }
    }

    // Tiny pixel wildflowers
    final flowerColors = [
      const Color(0xFFFFE066),
      const Color(0xFFF6A5C0),
      const Color(0xFFFFFFFF),
    ];
    for (var i = 0; i < 6; i++) {
      final fx = size.width * 0.46 + (i * px * 5.5);
      final fy = grassY + px * ((i % 3) + 1);
      if (fx < size.width - px * 3) {
        rect(fx, fy, px, px, flowerColors[i % flowerColors.length]);
      }
    }
  }

  /// 4) Atap Berbintang: Twilight skyline, glowing windows, hanging string fairy lights & fireflies.
  void _paintStarryRooftop(
    void Function(double, double, double, double, Color) rect,
    Size size,
    double px,
  ) {
    final sky1 = const Color(0xFF151932);
    final sky2 = const Color(0xFF26264E);
    final sky3 = const Color(0xFF3E3460);
    final parapetY = size.height - px * 5;

    rect(0, 0, size.width, parapetY * 0.45, sky1);
    rect(0, parapetY * 0.45, size.width, parapetY * 0.35, sky2);
    rect(0, parapetY * 0.80, size.width, parapetY * 0.25, sky3);

    // Crescent moon & twinkling stars
    rect(size.width - px * 9, px * 3, px * 4, px * 4, const Color(0xFFFFEA9E));
    rect(size.width - px * 8, px * 3, px * 2, px * 2, sky1);

    final twinkle = math.sin(t * math.pi * 2) * 0.5 + 0.5;
    final starCoords = [
      Offset(px * 6, px * 3),
      Offset(size.width * 0.28, px * 5),
      Offset(size.width * 0.48, px * 2),
      Offset(size.width * 0.66, px * 6),
      Offset(size.width * 0.80, px * 9),
    ];
    for (var i = 0; i < starCoords.length; i++) {
      final alpha = i.isEven ? (0.35 + twinkle * 0.65) : (1.0 - twinkle * 0.55);
      rect(
        starCoords[i].dx,
        starCoords[i].dy,
        px,
        px,
        const Color(0xFFFFF5D0).withValues(alpha: alpha),
      );
    }

    // Distant city skyline silhouette + warm glowing apartment windows
    final buildingColor = const Color(0xFF1A1830);
    final buildings = [
      (0.06, 8.0, 10.0),
      (0.18, 10.0, 14.0),
      (0.32, 9.0, 8.0),
      (0.55, 11.0, 13.0),
      (0.70, 9.0, 11.0),
      (0.84, 12.0, 9.0),
    ];
    for (final (xf, wPx, hPx) in buildings) {
      final bx = size.width * xf;
      final bh = hPx * px;
      rect(bx, parapetY - bh, wPx * px, bh, buildingColor);
      // Warm little pixel windows
      rect(bx + px * 2, parapetY - bh + px * 2, px, px, const Color(0xFFFFD37A).withValues(alpha: 0.75));
      rect(bx + px * 5, parapetY - bh + px * 4, px, px, const Color(0xFFFFD37A).withValues(alpha: 0.55));
    }

    // Hanging cozy string fairy lights (lampu tumblr)
    for (var i = 0; i < 9; i++) {
      final lx = (i + 0.5) * (size.width / 9);
      final sag = math.sin((i / 8) * math.pi) * px * 3;
      rect(lx, px * 1.5 + sag, px, px, const Color(0xFFFFD87D).withValues(alpha: 0.85));
      rect(
        lx - px * 0.5,
        px * 1.5 + sag,
        px * 2,
        px * 2,
        const Color(0xFFFFD87D).withValues(alpha: 0.18 + twinkle * 0.14),
      );
    }

    // Rooftop wooden parapet & deck
    rect(0, parapetY - px, size.width, px, const Color(0xFF5D465E));
    rect(0, parapetY, size.width, size.height - parapetY, const Color(0xFF392D42));

    // Gently bobbing pixel fireflies
    final ffY = parapetY - px * 4 + math.sin(t * math.pi * 2) * px * 1.5;
    rect(size.width * 0.42, ffY, px, px, const Color(0xFFE5FF8C));
    rect(size.width * 0.62, ffY - px * 2, px, px, const Color(0xFFE5FF8C).withValues(alpha: 0.75));
  }

  @override
  bool shouldRepaint(covariant _CozyHabitatDioramaPainter oldDelegate) =>
      oldDelegate.habitatId != habitatId ||
      oldDelegate.isDark != isDark ||
      oldDelegate.t != t ||
      oldDelegate.primary != primary;
}
