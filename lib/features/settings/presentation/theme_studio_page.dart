import 'package:flutter/services.dart';
import 'package:flutter_catasa/core/theme/app_typography.dart';
import 'package:flutter_catasa/core/theme/palette_catalog.dart';
import 'package:flutter_catasa/core/theme/semantic_colors.dart';
import 'package:flutter_catasa/core/theme/theme_provider.dart';
import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/core/widgets/bento_card.dart';
import 'package:flutter_catasa/core/widgets/expressive_shapes.dart';
import 'package:flutter_catasa/features/companions/domain/companion_models.dart';
import 'package:flutter_catasa/features/companions/presentation/cozy_habitat_scene.dart';
import 'package:flutter_catasa/features/companions/presentation/pixel_companion_widget.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:flutter_catasa/features/gamification/presentation/catasa_controller.dart';
import 'package:flutter_catasa/features/rewards/presentation/reward_vault_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Material You Theme & Pure Color Palette Studio.
class ThemeStudioPage extends StatelessWidget {
  const ThemeStudioPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final themeProvider = context.watch<ThemeProvider>();
    final ctrl = context.watch<CatasaController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Tema & Warna')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Live Cozy Habitat + Wavy Bar Preview
          BentoCard(
            radius: 28,
            tone: BentoCardTone.surfaceLow,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CozyHabitatSceneWidget(
                  habitatId: ctrl.profile.activeHabitatId,
                  height: 98,
                  borderRadius: 20,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        PixelCompanionWidget(
                          companionId: ctrl.profile.activeCompanionId,
                          mood: CompanionMood.prima,
                          size: 56,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surface.withValues(alpha: 0.88),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Warna ${themeProvider.palette.name}',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  themeProvider.mode == CatasaThemeMode.amoled
                                      ? 'AMOLED Pure Black · Hemat OLED'
                                      : themeProvider.palette.tagline,
                                  style: theme.textTheme.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ExpressiveWavyProgressBar(
                  value: 0.72,
                  color: scheme.primary,
                  height: 12,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Text('Mode Tampilan', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<CatasaThemeMode>(
              segments: const [
                ButtonSegment(value: CatasaThemeMode.system, label: Text('Sistem')),
                ButtonSegment(value: CatasaThemeMode.light, label: Text('Terang')),
                ButtonSegment(value: CatasaThemeMode.dark, label: Text('Gelap')),
                ButtonSegment(value: CatasaThemeMode.amoled, label: Text('AMOLED')),
              ],
              selected: {themeProvider.mode},
              showSelectedIcon: false,
              onSelectionChanged: (sel) {
                HapticFeedback.selectionClick();
                themeProvider.setMode(sel.first);
              },
            ),
          ),
          const SizedBox(height: 12),

          BentoCard(
            tone: BentoCardTone.surfaceLow,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: SwitchListTile(
              value: themeProvider.useDynamicColor,
              onChanged: (v) {
                HapticFeedback.selectionClick();
                themeProvider.setUseDynamicColor(v);
              },
              secondary: MsIcon(AppSymbols.wallpaper, color: scheme.primary),
              title: const Text('Ikuti Warna Sistem'),
              subtitle: const Text(
                'Mengambil aksen warna dinamis perangkat secara otomatis',
              ),
            ),
          ),
          const SizedBox(height: 18),

          Text('Pilihan Warna', style: theme.textTheme.titleSmall),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: PaletteCatalog.all.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 120,
            ),
            itemBuilder: (context, idx) {
              final pal = PaletteCatalog.all[idx];
              final unlocked =
                  pal.isFree || ctrl.isRewardUnlocked('palette:${pal.id}');
              final selected = !themeProvider.useDynamicColor &&
                  themeProvider.paletteId == pal.id;

              return BentoCard(
                tone: selected
                    ? BentoCardTone.primaryContainer
                    : BentoCardTone.surfaceLow,
                borderColor: selected ? scheme.primary : null,
                padding: const EdgeInsets.all(13),
                onTap: () {
                  HapticFeedback.selectionClick();
                  if (unlocked) {
                    themeProvider.setUseDynamicColor(false);
                    themeProvider.setPalette(pal.id);
                  } else {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RewardVaultPage(
                          initialCategory: RewardCategory.themePalette,
                        ),
                      ),
                    );
                  }
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        ConicPaletteSwatch(
                          seedColor: pal.seedColor,
                          variant: pal.variant,
                          brightness: scheme.brightness,
                          size: 32,
                          selected: selected,
                        ),
                        const Spacer(),
                        if (!unlocked)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: semantic.pointsContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${pal.pricePoints} Pts',
                              style: AppTypography.tabular(
                                theme.textTheme.labelSmall?.copyWith(
                                  color: semantic.onPointsContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      pal.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? scheme.onPrimaryContainer
                            : scheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      pal.tagline,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: selected
                            ? scheme.onPrimaryContainer.withValues(alpha: 0.8)
                            : scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
