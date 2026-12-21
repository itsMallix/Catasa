import 'package:flutter_catasa/core/theme/app_typography.dart';
import 'package:flutter_catasa/core/theme/semantic_colors.dart';
import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/core/widgets/bento_card.dart';
import 'package:flutter_catasa/core/widgets/cozy_progress_bar.dart';
import 'package:flutter_catasa/core/widgets/expressive_shapes.dart';
import 'package:flutter_catasa/features/companions/domain/companion_models.dart';
import 'package:flutter_catasa/features/companions/presentation/cozy_habitat_scene.dart';
import 'package:flutter_catasa/features/companions/presentation/pixel_companion_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Cozy Hero Bento Habitat hosting the illustrated animated pixel-art habitat
/// backdrop, pixel companion, wavy Health bar, Level/XP, Points & Streak.
class BentoHabitatCard extends StatelessWidget {
  const BentoHabitatCard({
    super.key,
    required this.displayName,
    required this.companionId,
    required this.companionName,
    required this.habitatId,
    required this.mood,
    required this.hp,
    required this.maxHp,
    required this.level,
    required this.xp,
    required this.xpToNextLevel,
    required this.points,
    required this.healthyStreak,
    required this.isRecoveryMode,
    required this.recoveryReflectionClaimed,
    required this.budgetShieldCount,
    required this.hideBalance,
    required this.onToggleHideBalance,
    required this.onTapPoints,
    this.onTapHabitat,
    this.onTapReflection,
    this.onTapBailout,
  });

  final String displayName;
  final String companionId;
  final String companionName;
  final String habitatId;
  final CompanionMood mood;
  final int hp;
  final int maxHp;
  final int level;
  final int xp;
  final int xpToNextLevel;
  final int points;
  final int healthyStreak;
  final bool isRecoveryMode;
  final bool recoveryReflectionClaimed;
  final int budgetShieldCount;
  final bool hideBalance;
  final VoidCallback onToggleHideBalance;
  final VoidCallback onTapPoints;
  final VoidCallback? onTapHabitat;
  final VoidCallback? onTapReflection;
  final VoidCallback? onTapBailout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final habitat = HabitatCatalog.byId(habitatId);

    final hpPercent = maxHp > 0 ? (hp / maxHp).clamp(0.0, 1.0) : 0.0;
    final xpPercent =
        xpToNextLevel > 0 ? (xp / xpToNextLevel).clamp(0.0, 1.0) : 0.0;

    final hpColor = isRecoveryMode
        ? semantic.warning
        : (hp <= 30
            ? semantic.danger
            : (hp <= 65 ? semantic.warning : semantic.health));

    return BentoCard(
      radius: 28,
      tone: isRecoveryMode ? BentoCardTone.recovery : BentoCardTone.surfaceLow,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top greeting & expressive points pill
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, $displayName',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Lv. $level · $companionName',
                      style: AppTypography.tabular(theme.textTheme.bodySmall),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Material(
                color: semantic.pointsContainer,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: onTapPoints,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 5, 12, 5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ExpressiveShapeBadge(
                          shape: ExpressiveShape.sunburst,
                          color: semantic.points.withValues(alpha: 0.22),
                          size: 24,
                          spin: true,
                          spinDuration: const Duration(seconds: 20),
                          child: MsIcon(
                            AppSymbols.autoAwesome,
                            size: 14,
                            filled: true,
                            color: semantic.points,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$points Pts',
                          style: AppTypography.tabular(
                            theme.textTheme.labelMedium?.copyWith(
                              color: semantic.onPointsContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                tooltip:
                    hideBalance ? 'Tampilkan Nominal' : 'Sembunyikan Nominal',
                visualDensity: VisualDensity.compact,
                onPressed: onToggleHideBalance,
                icon: MsIcon(
                  hideBalance ? AppSymbols.visibilityOff : AppSymbols.visibility,
                  size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Full Illustrated Animated Pixel-Art Habitat Banner!
          GestureDetector(
            onTap: onTapHabitat,
            child: CozyHabitatSceneWidget(
              habitatId: habitatId,
              borderRadius: 24,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Habitat name tag + streak/mood/shield pills
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _MiniStatusPill(
                          icon: AppSymbols.home,
                          label: habitat.name,
                          bg: scheme.surface.withValues(alpha: 0.86),
                          fg: scheme.primary,
                        ),
                        _MiniStatusPill(
                          icon: isRecoveryMode
                              ? AppSymbols.batterySaver
                              : AppSymbols.favorite,
                          label: mood.label,
                          bg: scheme.surface.withValues(alpha: 0.86),
                          fg: hpColor,
                        ),
                        _MiniStatusPill(
                          icon: AppSymbols.localFireDepartment,
                          label: '$healthyStreak Hari',
                          bg: scheme.surface.withValues(alpha: 0.86),
                          fg: semantic.points,
                        ),
                        if (budgetShieldCount > 0)
                          _MiniStatusPill(
                            icon: AppSymbols.shield,
                            label: 'x$budgetShieldCount',
                            bg: semantic.surplusContainer.withValues(alpha: 0.94),
                            fg: semantic.onSurplusContainer,
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Companion resting directly on the habitat floor/rug
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: PixelCompanionWidget(
                          companionId: companionId,
                          mood: mood,
                          size: 80,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Expressive Wavy Health (HP) Bar & XP Bar
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isRecoveryMode ? 'Pemulihan' : 'Health',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$hp/$maxHp HP',
                          style: AppTypography.tabular(
                            theme.textTheme.labelMedium?.copyWith(
                              color: hpColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          maxLines: 1,
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ExpressiveWavyProgressBar(
                      value: hpPercent,
                      color: hpColor,
                      height: 12,
                      showThumb: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'XP',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$xp/$xpToNextLevel',
                          style: AppTypography.tabular(
                            theme.textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          maxLines: 1,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    CozyProgressBar(
                      value: xpPercent,
                      color: scheme.primary,
                      height: 10,
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Recovery Mode Action Strip
          if (isRecoveryMode) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surface.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      MsIcon(
                        AppSymbols.batterySaver,
                        size: 18,
                        filled: true,
                        color: semantic.onRecoveryBanner,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Mode Pemulihan · Multiplier 0.5x sampai 80 HP',
                          style: AppTypography.tabular(
                            theme.textTheme.labelMedium?.copyWith(
                              color: semantic.onRecoveryBanner,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (!recoveryReflectionClaimed && onTapReflection != null)
                        Expanded(
                          child: FilledButton.tonalIcon(
                            onPressed: onTapReflection,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 42),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                            ),
                            icon: const MsIcon(AppSymbols.editNote, size: 18),
                            label: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Refleksi (+20 HP)'),
                            ),
                          ),
                        ),
                      if (!recoveryReflectionClaimed &&
                          onTapReflection != null &&
                          onTapBailout != null)
                        const SizedBox(width: 8),
                      if (onTapBailout != null)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: onTapBailout,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 42),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                            ),
                            icon: const MsIcon(AppSymbols.bolt, size: 18),
                            label: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Bailout Instan'),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniStatusPill extends StatelessWidget {
  const _MiniStatusPill({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });

  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MsIcon(icon, size: 13, filled: true, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.tabular(
              theme.textTheme.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
