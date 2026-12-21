import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_catasa/core/theme/semantic_colors.dart';
import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/core/widgets/bento_card.dart';
import 'package:flutter_catasa/core/widgets/expressive_shapes.dart';
import 'package:flutter_catasa/features/companions/domain/companion_models.dart';
import 'package:flutter_catasa/features/companions/presentation/cozy_habitat_scene.dart';
import 'package:flutter_catasa/features/companions/presentation/pixel_companion_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Epic Material 3 Expressive Onboarding with floating morphing shapes
/// (sunburst, cookie, diamond, arch, clover, sparkle), live swipe parallax,
/// cozy habitat diorama preview & spring entrance choreography.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.onStartSetup,
  });

  final VoidCallback onStartSetup;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _ambientCtrl;
  double _pageOffset = 0.0;
  int _index = 0;

  static const _slides = [
    (
      companionId: 'mochi',
      habitatId: 'kamar_hangat',
      mood: CompanionMood.prima,
      heroShape: ExpressiveShape.cookie,
      badge: 'Catat Tanpa Stres',
      title: 'Catat keuangan sehangat pulang ke rumah',
      body:
          'Desain Bento yang lega dan menenangkan. Catat pengeluaran, pemasukan, atau transfer antar dompet cukup dalam 3 detik.',
      highlights: [
        (AppSymbols.bolt, ExpressiveShape.sunburst, 'Catat < 3 detik'),
        (AppSymbols.wifiOff, ExpressiveShape.diamond, '100% offline'),
      ],
    ),
    (
      companionId: 'kobo',
      habitatId: 'kedai_kopi',
      mood: CompanionMood.waspada,
      heroShape: ExpressiveShape.sunburst,
      badge: 'Budget 3-Lapis',
      title: 'Jaga budget harian, mingguan & bulanan',
      body:
          'Melewati budget akan mengurangi Health secara adil. Salah ketik nominal? Edit kapan saja, Health otomatis pulih kembali!',
      highlights: [
        (AppSymbols.favorite, ExpressiveShape.clover, 'Health & Pemulihan'),
        (AppSymbols.shield, ExpressiveShape.arch, 'Budget Shield'),
      ],
    ),
    (
      companionId: 'poko',
      habitatId: 'taman_piknik',
      mood: CompanionMood.surplus,
      heroShape: ExpressiveShape.clover,
      badge: 'Surplus & Cozy Vault',
      title: 'Hemat hari ini, panen poin & habitat cozy',
      body:
          'Setiap hari di bawah budget memberimu Catasa Points & XP. Tukarkan untuk teman pixel baru, suasana habitat, dan warna tema.',
      highlights: [
        (AppSymbols.autoAwesome, ExpressiveShape.cookie, 'Bonus Surplus'),
        (AppSymbols.palette, ExpressiveShape.hexagon, 'Multi-Warna'),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _pageController.addListener(() {
      if (_pageController.hasClients) {
        setState(() {
          _pageOffset = _pageController.page ?? _index.toDouble();
        });
      }
    });
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    HapticFeedback.lightImpact();
    if (_index < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 460),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onStartSetup();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;

    return Scaffold(
      body: Stack(
        children: [
          // Epic ambient floating Material 3 Expressive shapes with parallax!
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _ambientCtrl,
                builder: (context, _) {
                  final t = _ambientCtrl.value * math.pi * 2;
                  return Stack(
                    children: [
                      // Top-right orbiting sunburst
                      Positioned(
                        right: -36 - (_pageOffset * 28),
                        top: 32 + math.sin(t) * 12,
                        child: Transform.rotate(
                          angle: t * 0.45,
                          child: ExpressiveShapeBadge(
                            shape: ExpressiveShape.sunburst,
                            color: scheme.primaryContainer.withValues(alpha: 0.45),
                            size: 138,
                          ),
                        ),
                      ),
                      // Mid-left floating diamond
                      Positioned(
                        left: -26 + (_pageOffset * 18),
                        top: 210 + math.cos(t * 1.1) * 14,
                        child: Transform.rotate(
                          angle: -t * 0.3,
                          child: ExpressiveShapeBadge(
                            shape: ExpressiveShape.diamond,
                            color: scheme.tertiaryContainer.withValues(alpha: 0.42),
                            size: 86,
                          ),
                        ),
                      ),
                      // Bottom-right swaying arch
                      Positioned(
                        right: 12 - (_pageOffset * 14),
                        bottom: 112 + math.sin(t * 0.9 + 1.2) * 10,
                        child: Transform.rotate(
                          angle: 0.14 + math.sin(t) * 0.08,
                          child: ExpressiveShapeBadge(
                            shape: ExpressiveShape.arch,
                            color: scheme.secondaryContainer.withValues(alpha: 0.38),
                            size: 74,
                          ),
                        ),
                      ),
                      // Floating sparkle accents
                      Positioned(
                        left: 44 + math.sin(t * 1.3) * 8,
                        top: 98 + math.cos(t * 1.3) * 6,
                        child: ExpressiveShapeBadge(
                          shape: ExpressiveShape.sparkle,
                          color: semantic.points.withValues(alpha: 0.45),
                          size: 22,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          // Foreground Onboarding Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                children: [
                  // Top Bar with Expressive Cookie Logo Badge
                  Row(
                    children: [
                      Row(
                        children: [
                          ExpressiveShapeBadge(
                            shape: ExpressiveShape.cookie,
                            color: scheme.primary,
                            size: 38,
                            spin: true,
                            spinDuration: const Duration(seconds: 22),
                            child: MsIcon(
                              AppSymbols.savings,
                              size: 20,
                              filled: true,
                              color: scheme.onPrimary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'catasa',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          widget.onStartSetup();
                        },
                        child: const Text('Lewati'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Expressive Slide Viewport
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (i) {
                        HapticFeedback.selectionClick();
                        setState(() => _index = i);
                      },
                      itemBuilder: (context, i) {
                        final slide = _slides[i];
                        final delta = (_pageOffset - i).clamp(-1.0, 1.0);
                        final scale = (1.0 - (delta.abs() * 0.08)).clamp(0.9, 1.0);
                        final opacity = (1.0 - (delta.abs() * 0.45)).clamp(0.4, 1.0);

                        return Opacity(
                          opacity: opacity,
                          child: Transform.scale(
                            scale: scale,
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Hero Cozy Habitat + Spinning Expressive Companion Stage
                                  BentoCard(
                                    radius: 30,
                                    tone: BentoCardTone.surfaceLow,
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      children: [
                                        CozyHabitatSceneWidget(
                                          habitatId: slide.habitatId,
                                          height: 186,
                                          borderRadius: 24,
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              // Badge pill top-left
                                              Positioned(
                                                top: 12,
                                                left: 12,
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: scheme.surface
                                                        .withValues(alpha: 0.88),
                                                    borderRadius:
                                                        BorderRadius.circular(999),
                                                  ),
                                                  child: Text(
                                                    slide.badge,
                                                    style: theme.textTheme.labelMedium
                                                        ?.copyWith(
                                                      color: scheme.primary,
                                                      fontWeight: FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              // Epic spinning expressive medallion + pixel companion!
                                              Transform.translate(
                                                offset: Offset(delta * -26, 8),
                                                child: TweenAnimationBuilder<double>(
                                                  key: ValueKey('hero_${slide.companionId}_$_index'),
                                                  tween: Tween(begin: 0.82, end: 1.0),
                                                  duration: const Duration(milliseconds: 520),
                                                  curve: Curves.easeOutBack,
                                                  builder: (context, s, child) =>
                                                      Transform.scale(
                                                    scale: s,
                                                    child: child,
                                                  ),
                                                  child: ExpressiveShapeBadge(
                                                    shape: slide.heroShape,
                                                    color: scheme.surface
                                                        .withValues(alpha: 0.90),
                                                    borderColor: scheme.primary
                                                        .withValues(alpha: 0.35),
                                                    borderWidth: 2,
                                                    size: 122,
                                                    spin: true,
                                                    spinDuration:
                                                        const Duration(seconds: 24),
                                                    child: PixelCompanionWidget(
                                                      companionId: slide.companionId,
                                                      mood: slide.mood,
                                                      size: 84,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            for (var j = 0;
                                                j < slide.highlights.length;
                                                j++) ...[
                                              if (j > 0) const SizedBox(width: 10),
                                              Expanded(
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 9,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: scheme.surfaceContainerHigh
                                                        .withValues(alpha: 0.72),
                                                    borderRadius:
                                                        BorderRadius.circular(18),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      ExpressiveShapeBadge(
                                                        shape: slide.highlights[j].$2,
                                                        color: j == 0
                                                            ? semantic.surplusContainer
                                                            : semantic.pointsContainer,
                                                        size: 30,
                                                        child: MsIcon(
                                                          slide.highlights[j].$1,
                                                          size: 16,
                                                          filled: true,
                                                          color: j == 0
                                                              ? semantic.surplus
                                                              : semantic.points,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Expanded(
                                                        child: Text(
                                                          slide.highlights[j].$3,
                                                          style: theme
                                                              .textTheme.labelSmall
                                                              ?.copyWith(
                                                            color: scheme.onSurface,
                                                            fontWeight: FontWeight.w700,
                                                          ),
                                                          maxLines: 2,
                                                          overflow:
                                                              TextOverflow.ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 22),

                                  // Staggered spring copy entrance
                                  TweenAnimationBuilder<double>(
                                    key: ValueKey('copy_$_index'),
                                    tween: Tween(begin: 0.0, end: 1.0),
                                    duration: const Duration(milliseconds: 420),
                                    curve: Curves.easeOutCubic,
                                    builder: (context, val, child) => Opacity(
                                      opacity: val,
                                      child: Transform.translate(
                                        offset: Offset(0, (1 - val) * 14),
                                        child: child,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          slide.title,
                                          style: theme.textTheme.headlineMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          slide.body,
                                          style: theme.textTheme.bodyLarge
                                              ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Bottom Expressive Indicator Pills + CTA
                  Row(
                    children: [
                      Row(
                        children: [
                          for (var i = 0; i < _slides.length; i++)
                            GestureDetector(
                              onTap: () => _pageController.animateToPage(
                                i,
                                duration: const Duration(milliseconds: 360),
                                curve: Curves.easeOutCubic,
                              ),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 320),
                                curve: Curves.easeOutBack,
                                margin: const EdgeInsets.only(right: 7),
                                width: i == _index ? 30 : 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: i == _index
                                      ? scheme.primary
                                      : scheme.outlineVariant,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: _next,
                        icon: MsIcon(
                          _index == _slides.length - 1
                              ? AppSymbols.arrowForward
                              : AppSymbols.chevronRight,
                          size: 20,
                        ),
                        label: Text(
                          _index == _slides.length - 1 ? 'Mulai Setup' : 'Lanjut',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
