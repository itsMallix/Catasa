import 'package:flutter/services.dart';
import 'package:flutter_catasa/core/constants/game_constants.dart';
import 'package:flutter_catasa/core/theme/app_typography.dart';
import 'package:flutter_catasa/core/theme/semantic_colors.dart';
import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/core/widgets/bento_card.dart';
import 'package:flutter_catasa/core/widgets/expressive_shapes.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:flutter_catasa/features/gamification/presentation/catasa_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Opens the cozy 1-tap Overbudget Trigger Reflection sheet (+20 HP in Recovery Mode).
Future<void> showRecoveryReflectionSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetCtx) => const _RecoveryReflectionSheet(),
  );
}

/// Opens the Instant Bailout sheet (Health Elixir or 50 Catasa Points -> 100 HP).
Future<void> showInstantBailoutSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetCtx) => const _InstantBailoutSheet(),
  );
}

class _RecoveryReflectionSheet extends StatefulWidget {
  const _RecoveryReflectionSheet();

  @override
  State<_RecoveryReflectionSheet> createState() =>
      _RecoveryReflectionSheetState();
}

class _RecoveryReflectionSheetState extends State<_RecoveryReflectionSheet> {
  OverbudgetTriggerTag _selectedTag = OverbudgetTriggerTag.jajanImpulsif;
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Refleksi Sebentar Yuk',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Nggak apa-apa kok. Pilih pemicu utama overbudget kali ini untuk memulihkan +20 HP sekaligus membantu analitikmu.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: OverbudgetTriggerTag.values.map((tag) {
                return ChoiceChip(
                  selected: _selectedTag == tag,
                  label: Text(tag.label),
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedTag = tag);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan singkat (opsional)',
                hintText: 'Misal: Lagi banyak acara bareng teman minggu ini',
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () async {
                  HapticFeedback.lightImpact();
                  final ctrl = context.read<CatasaController>();
                  final feedback = await ctrl.submitRecoveryReflection(
                    tag: _selectedTag,
                    note: _noteCtrl.text,
                  );
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(feedback.message)),
                  );
                },
                icon: const MsIcon(AppSymbols.favorite, filled: true, size: 18),
                label: const Text('Simpan Refleksi (+20 HP)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InstantBailoutSheet extends StatelessWidget {
  const _InstantBailoutSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final stats = context.watch<CatasaController>().stats;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bailout Instan',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Keluar langsung dari Mode Pemulihan dan pulihkan Health ke 100/100 HP.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          BentoCard(
            tone: BentoCardTone.surfaceLow,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                ExpressiveShapeBadge(
                  shape: ExpressiveShape.arch,
                  color: semantic.surplusContainer,
                  size: 44,
                  child: MsIcon(
                    AppSymbols.localDrink,
                    filled: true,
                    color: semantic.surplus,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gunakan Health Elixir',
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        'Tersedia: ${stats.healthElixirCount}x',
                        style: AppTypography.tabular(theme.textTheme.bodySmall),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonal(
                  onPressed: stats.healthElixirCount > 0
                      ? () async {
                          final fb = await context
                              .read<CatasaController>()
                              .triggerInstantBailout(useElixir: true);
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(fb.message)),
                          );
                        }
                      : null,
                  child: const Text('Pakai'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          BentoCard(
            tone: BentoCardTone.surfaceLow,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                ExpressiveShapeBadge(
                  shape: ExpressiveShape.sunburst,
                  color: semantic.pointsContainer,
                  size: 44,
                  spin: true,
                  child: MsIcon(
                    AppSymbols.autoAwesome,
                    filled: true,
                    color: semantic.points,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tukar ${GameConstants.instantBailoutCostPoints} Catasa Points',
                        style: AppTypography.tabular(theme.textTheme.titleSmall),
                      ),
                      Text(
                        'Saldo poinmu: ${stats.points} Pts',
                        style: AppTypography.tabular(theme.textTheme.bodySmall),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed:
                      stats.points >= GameConstants.instantBailoutCostPoints
                          ? () async {
                              final fb = await context
                                  .read<CatasaController>()
                                  .triggerInstantBailout(useElixir: false);
                              if (!context.mounted) return;
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(fb.message)),
                              );
                            }
                          : null,
                  child: const Text('Tukar'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
