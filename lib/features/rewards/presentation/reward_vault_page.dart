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
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class RewardVaultPage extends StatefulWidget {
  const RewardVaultPage({
    super.key,
    this.initialCategory = RewardCategory.companion,
  });

  final RewardCategory initialCategory;

  @override
  State<RewardVaultPage> createState() => _RewardVaultPageState();
}

class _RewardVaultPageState extends State<RewardVaultPage> {
  late RewardCategory _category;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  Future<void> _buy(RewardItem item) async {
    HapticFeedback.lightImpact();
    final ctrl = context.read<CatasaController>();
    final fb = await ctrl.purchaseReward(item);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(fb.message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final ctrl = context.watch<CatasaController>();
    final themeProvider = context.watch<ThemeProvider>();

    final items = RewardCatalog.all
        .where((i) => i.category == _category)
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reward Vault'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: semantic.pointsContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MsIcon(
                    AppSymbols.autoAwesome,
                    size: 16,
                    filled: true,
                    color: semantic.points,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${ctrl.stats.points} Pts',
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
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<RewardCategory>(
                segments: const [
                  ButtonSegment(
                    value: RewardCategory.companion,
                    label: Text('Teman'),
                  ),
                  ButtonSegment(
                    value: RewardCategory.habitat,
                    label: Text('Habitat'),
                  ),
                  ButtonSegment(
                    value: RewardCategory.themePalette,
                    label: Text('Warna'),
                  ),
                  ButtonSegment(
                    value: RewardCategory.utility,
                    label: Text('Utility'),
                  ),
                ],
                selected: {_category},
                showSelectedIcon: false,
                onSelectionChanged: (sel) =>
                    setState(() => _category = sel.first),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final item = items[idx];
                final unlocked =
                    !item.isConsumable && ctrl.isRewardUnlocked(item.id);
                final isEquipped = switch (item.category) {
                  RewardCategory.companion =>
                    ctrl.profile.activeCompanionId == item.refId,
                  RewardCategory.habitat =>
                    ctrl.profile.activeHabitatId == item.refId,
                  RewardCategory.themePalette =>
                    themeProvider.paletteId == item.refId,
                  RewardCategory.utility => false,
                };

                final ownedQty = item.refId == 'budget_shield'
                    ? ctrl.stats.budgetShieldCount
                    : (item.refId == 'health_elixir'
                        ? ctrl.stats.healthElixirCount
                        : 0);

                // Special rich illustrated diorama banner card for Habitats!
                if (item.category == RewardCategory.habitat) {
                  return BentoCard(
                    tone: isEquipped
                        ? BentoCardTone.primaryContainer
                        : BentoCardTone.surfaceLow,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CozyHabitatSceneWidget(
                          habitatId: item.refId,
                          height: 112,
                          borderRadius: 18,
                          child: Align(
                            alignment: Alignment.bottomLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 14, bottom: 8),
                              child: PixelCompanionWidget(
                                companionId: ctrl.profile.activeCompanionId,
                                mood: CompanionMood.prima,
                                size: 54,
                                animate: false,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: isEquipped
                                          ? scheme.onPrimaryContainer
                                          : scheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.description,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: isEquipped
                                          ? scheme.onPrimaryContainer
                                              .withValues(alpha: 0.85)
                                          : scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            _buildActionButton(
                              context,
                              item: item,
                              unlocked: unlocked,
                              isEquipped: isEquipped,
                              ctrl: ctrl,
                              themeProvider: themeProvider,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }

                return BentoCard(
                  tone: isEquipped
                      ? BentoCardTone.primaryContainer
                      : BentoCardTone.surfaceLow,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      _buildPreviewBadge(context, item, idx, isEquipped),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: isEquipped
                                    ? scheme.onPrimaryContainer
                                    : scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.description,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isEquipped
                                    ? scheme.onPrimaryContainer
                                        .withValues(alpha: 0.85)
                                    : scheme.onSurfaceVariant,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (item.isConsumable) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Dimiliki: ${ownedQty}x',
                                style: AppTypography.tabular(
                                  theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      _buildActionButton(
                        context,
                        item: item,
                        unlocked: unlocked,
                        isEquipped: isEquipped,
                        ctrl: ctrl,
                        themeProvider: themeProvider,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required RewardItem item,
    required bool unlocked,
    required bool isEquipped,
    required CatasaController ctrl,
    required ThemeProvider themeProvider,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (isEquipped) {
      return Chip(
        label: const Text('Aktif'),
        backgroundColor: scheme.surface.withValues(alpha: 0.85),
      );
    }
    if (unlocked) {
      return FilledButton.tonal(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 14),
        ),
        onPressed: () async {
          HapticFeedback.selectionClick();
          switch (item.category) {
            case RewardCategory.companion:
              await ctrl.equipCompanion(item.refId);
            case RewardCategory.habitat:
              await ctrl.equipHabitat(item.refId);
            case RewardCategory.themePalette:
              await themeProvider.setUseDynamicColor(false);
              await themeProvider.setPalette(item.refId);
            case RewardCategory.utility:
              break;
          }
        },
        child: const Text('Pakai'),
      );
    }
    return FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
      onPressed: ctrl.stats.points >= item.pricePoints ? () => _buy(item) : null,
      child: Text(
        '${item.pricePoints} Pts',
        style: AppTypography.tabular(theme.textTheme.labelMedium),
      ),
    );
  }

  Widget _buildPreviewBadge(
    BuildContext context,
    RewardItem item,
    int index,
    bool isEquipped,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;

    switch (item.category) {
      case RewardCategory.companion:
        return ExpressiveShapeBadge(
          shape: ExpressiveShapePath.forIndex(index),
          color: scheme.secondaryContainer.withValues(alpha: 0.78),
          size: 62,
          spin: isEquipped,
          child: PixelCompanionWidget(
            companionId: item.refId,
            mood: CompanionMood.prima,
            size: 46,
            animate: false,
          ),
        );
      case RewardCategory.habitat:
        return const SizedBox.shrink();
      case RewardCategory.themePalette:
        final pal = PaletteCatalog.byId(item.refId);
        return ConicPaletteSwatch(
          seedColor: pal.seedColor,
          variant: pal.variant,
          brightness: scheme.brightness,
          size: 52,
          selected: isEquipped,
        );
      case RewardCategory.utility:
        final isShield = item.refId == 'budget_shield';
        return ExpressiveShapeBadge(
          shape: isShield ? ExpressiveShape.arch : ExpressiveShape.sunburst,
          color:
              isShield ? semantic.surplusContainer : semantic.pointsContainer,
          size: 56,
          child: MsIcon(
            isShield ? AppSymbols.shield : AppSymbols.localDrink,
            filled: true,
            color: isShield ? semantic.surplus : semantic.points,
            size: 26,
          ),
        );
    }
  }
}
