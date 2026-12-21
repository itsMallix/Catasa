import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_catasa/core/theme/app_typography.dart';
import 'package:flutter_catasa/core/theme/semantic_colors.dart';
import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/core/utils/category_icon_registry.dart';
import 'package:flutter_catasa/core/utils/currency_formatter.dart';
import 'package:flutter_catasa/core/utils/date_cycle_helper.dart';
import 'package:flutter_catasa/core/widgets/bento_card.dart';
import 'package:flutter_catasa/core/widgets/bento_metric_tile.dart';
import 'package:flutter_catasa/core/widgets/cozy_progress_bar.dart';
import 'package:flutter_catasa/core/widgets/expressive_shapes.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:flutter_catasa/features/gamification/presentation/catasa_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

enum _ActivityTab { analytics, missions }

class ActivityHubPage extends StatefulWidget {
  const ActivityHubPage({super.key});

  @override
  State<ActivityHubPage> createState() => _ActivityHubPageState();
}

class _ActivityHubPageState extends State<ActivityHubPage> {
  _ActivityTab _tab = _ActivityTab.analytics;

  Future<void> _showAddChallengeDialog() async {
    await showDialog<void>(
      context: context,
      builder: (_) => const _AddChallengeDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analitik & Misi'),
        actions: [
          if (_tab == _ActivityTab.missions)
            IconButton(
              tooltip: 'Tambah Misi',
              onPressed: _showAddChallengeDialog,
              icon: const MsIcon(AppSymbols.addCircle),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<_ActivityTab>(
                segments: const [
                  ButtonSegment(
                    value: _ActivityTab.analytics,
                    icon: MsIcon(AppSymbols.donutLarge, size: 18),
                    label: Text('Analitik'),
                  ),
                  ButtonSegment(
                    value: _ActivityTab.missions,
                    icon: MsIcon(AppSymbols.flag, size: 18),
                    label: Text('Misi & Lencana'),
                  ),
                ],
                selected: {_tab},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _tab = s.first),
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: _tab == _ActivityTab.analytics
                  ? const _AnalyticsView(key: ValueKey('analytics'))
                  : const _MissionsView(key: ValueKey('missions')),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dedicated StatefulWidget dialog so TextEditingControllers dispose safely
/// AFTER the dialog exit animation completes.
class _AddChallengeDialog extends StatefulWidget {
  const _AddChallengeDialog();

  @override
  State<_AddChallengeDialog> createState() => _AddChallengeDialogState();
}

class _AddChallengeDialogState extends State<_AddChallengeDialog> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  ChallengeKind _kind = ChallengeKind.frugal;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Misi Baru'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SegmentedButton<ChallengeKind>(
            segments: const [
              ButtonSegment(
                value: ChallengeKind.frugal,
                label: Text('Tantangan'),
              ),
              ButtonSegment(
                value: ChallengeKind.routine,
                label: Text('Rutinitas'),
              ),
            ],
            selected: {_kind},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Judul Misi',
              hintText: 'Misal: Masak makan malam sendiri',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _descCtrl,
            decoration: const InputDecoration(
              labelText: 'Deskripsi singkat',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () async {
            if (_titleCtrl.text.trim().isEmpty) return;
            await context.read<CatasaController>().addCustomChallenge(
                  title: _titleCtrl.text,
                  description: _descCtrl.text,
                  kind: _kind,
                );
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _AnalyticsView extends StatelessWidget {
  const _AnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final ctrl = context.watch<CatasaController>();
    final hidden = ctrl.profile.hideBalanceMode;

    final cycle = DateCycleHelper.monthlyCycle(
      ctrl.now,
      paydayDay: ctrl.profile.paydayDay,
    );
    final monthTx = ctrl.transactions.where(
      (t) => !t.occurredAt.isBefore(cycle.start) && !t.occurredAt.isAfter(cycle.end),
    );

    var monthIncome = 0;
    var monthExpense = 0;
    final byCategory = <String, int>{};

    for (final tx in monthTx) {
      if (tx.type == TransactionType.income) {
        monthIncome += tx.amount;
      } else if (tx.type == TransactionType.expense) {
        monthExpense += tx.amount;
        byCategory[tx.categoryId] = (byCategory[tx.categoryId] ?? 0) + tx.amount;
      }
    }

    final sortedCats = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final donutColors = [
      scheme.primary,
      scheme.tertiary,
      semantic.points,
      semantic.surplus,
      scheme.secondary,
      semantic.danger,
    ];

    final triggerCounts = <OverbudgetTriggerTag, int>{};
    for (final r in ctrl.reflections) {
      triggerCounts[r.triggerTag] = (triggerCounts[r.triggerTag] ?? 0) + 1;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      children: [
        Row(
          children: [
            Expanded(
              child: BentoMetricTile(
                label: 'Masuk Siklus Ini',
                value: CurrencyFormatter.formatIdr(
                  monthIncome,
                  compact: monthIncome >= 10000000,
                  hidden: hidden,
                ),
                icon: AppSymbols.arrowDownward,
                shape: ExpressiveShape.clover,
                iconBackgroundColor: semantic.surplusContainer,
                iconColor: semantic.surplus,
                valueColor: semantic.surplus,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BentoMetricTile(
                label: 'Keluar Siklus Ini',
                value: CurrencyFormatter.formatIdr(
                  monthExpense,
                  compact: monthExpense >= 10000000,
                  hidden: hidden,
                ),
                icon: AppSymbols.arrowUpward,
                shape: ExpressiveShape.diamond,
                iconBackgroundColor: semantic.dangerContainer,
                iconColor: semantic.danger,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        BentoCard(
          tone: BentoCardTone.surfaceLow,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pengeluaran per Kategori',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Siklus ${DateCycleHelper.formatShortDate(cycle.start)} – ${DateCycleHelper.formatShortDate(cycle.end)}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              if (sortedCats.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Center(
                    child: Text(
                      'Catat pengeluaran pertamamu untuk melihat grafik kategori.',
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    SizedBox(
                      width: 112,
                      height: 112,
                      child: CustomPaint(
                        painter: _CozyDonutPainter(
                          values: sortedCats
                              .take(6)
                              .map((e) => e.value.toDouble())
                              .toList(),
                          colors: donutColors,
                          trackColor: scheme.surfaceContainerHighest,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${sortedCats.length}',
                                style: AppTypography.tabular(
                                  theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text(
                                'Kategori',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        children: [
                          for (var i = 0;
                              i < math.min(5, sortedCats.length);
                              i++) ...[
                            if (i > 0) const SizedBox(height: 8),
                            _CategoryBreakdownRow(
                              name: ctrl.categoryById(sortedCats[i].key).name,
                              icon: CategoryIconRegistry.iconFor(
                                ctrl.categoryById(sortedCats[i].key).iconKey,
                              ),
                              shape: CategoryIconRegistry.shapeFor(
                                ctrl.categoryById(sortedCats[i].key).iconKey,
                              ),
                              amount: sortedCats[i].value,
                              percent: monthExpense > 0
                                  ? sortedCats[i].value / monthExpense
                                  : 0,
                              color: donutColors[i % donutColors.length],
                              hidden: hidden,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        _SurplusCalendarHeatmapCard(ctrl: ctrl),

        if (triggerCounts.isNotEmpty) ...[
          const SizedBox(height: 12),
          BentoCard(
            tone: BentoCardTone.surfaceLow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pemicu Overbudget Terbesar',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                for (final entry in triggerCounts.entries) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key.label,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        Text(
                          '${entry.value}x',
                          style: AppTypography.tabular(
                            theme.textTheme.labelLarge?.copyWith(
                              color: semantic.warning,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CategoryBreakdownRow extends StatelessWidget {
  const _CategoryBreakdownRow({
    required this.name,
    required this.icon,
    required this.shape,
    required this.amount,
    required this.percent,
    required this.color,
    required this.hidden,
  });

  final String name;
  final IconData icon;
  final ExpressiveShape shape;
  final int amount;
  final double percent;
  final Color color;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ExpressiveShapeBadge(
              shape: shape,
              color: color.withValues(alpha: 0.16),
              size: 20,
              child: MsIcon(icon, size: 12, filled: true, color: color),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                name,
                style: theme.textTheme.labelMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              CurrencyFormatter.formatIdr(amount, compact: true, hidden: hidden),
              style: AppTypography.tabular(
                theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        CozyProgressBar(value: percent, color: color, height: 5),
      ],
    );
  }
}

class _CozyDonutPainter extends CustomPainter {
  const _CozyDonutPainter({
    required this.values,
    required this.colors,
    required this.trackColor,
  });

  final List<double> values;
  final List<Color> colors;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<double>(0, (s, v) => s + v);
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.shortestSide / 2) - 9,
    );
    const stroke = 14.0;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = trackColor;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    if (total <= 0) return;

    var startAngle = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = (values[i] / total) * math.pi * 2;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt
        ..color = colors[i % colors.length];
      canvas.drawArc(
        rect,
        startAngle,
        math.max(0.04, sweep - 0.04),
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _CozyDonutPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.colors != colors;
}

class _SurplusCalendarHeatmapCard extends StatelessWidget {
  const _SurplusCalendarHeatmapCard({required this.ctrl});

  final CatasaController ctrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final now = ctrl.now;
    final daysCount = DateCycleHelper.daysInMonth(now.year, now.month);

    return BentoCard(
      tone: BentoCardTone.surfaceLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Kalender Surplus',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                DateCycleHelper.formatMonthYear(now),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                maxLines: 1,
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: daysCount,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
            ),
            itemBuilder: (context, index) {
              final day = index + 1;
              final date = DateTime(now.year, now.month, day);
              final key = DateCycleHelper.dailyKey(date);
              final rec = ctrl.periodRecords['daily:$key'];
              final isToday = DateCycleHelper.isSameDay(date, now);

              Color cellBg =
                  scheme.surfaceContainerHighest.withValues(alpha: 0.45);
              Color textFg = scheme.onSurfaceVariant;

              if (rec != null) {
                if (rec.status == PeriodRecordStatus.settledSurplus ||
                    rec.noSpendConfirmed) {
                  cellBg = semantic.surplusContainer;
                  textFg = semantic.onSurplusContainer;
                } else if (rec.status == PeriodRecordStatus.settledOverbudget ||
                    (rec.budgetLimit > 0 && rec.totalSpent > rec.budgetLimit)) {
                  cellBg = semantic.dangerContainer;
                  textFg = semantic.onDangerContainer;
                } else if (rec.totalSpent > 0) {
                  cellBg = semantic.warningContainer;
                  textFg = semantic.onWarningContainer;
                }
              }

              return Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cellBg,
                  borderRadius: BorderRadius.circular(10),
                  border: isToday
                      ? Border.all(color: scheme.primary, width: 1.8)
                      : null,
                ),
                child: Text(
                  '$day',
                  style: AppTypography.tabular(
                    theme.textTheme.labelSmall?.copyWith(
                      color: textFg,
                      fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _LegendDot(color: semantic.surplusContainer, label: 'Surplus'),
              _LegendDot(color: semantic.warningContainer, label: 'Aktif'),
              _LegendDot(color: semantic.dangerContainer, label: 'Overbudget'),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
  }
}

class _MissionsView extends StatelessWidget {
  const _MissionsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final ctrl = context.watch<CatasaController>();
    final todayKey = DateCycleHelper.dailyKey(ctrl.now);

    final frugal = ctrl.challenges
        .where((c) => c.kind == ChallengeKind.frugal)
        .toList(growable: false);
    final routines = ctrl.challenges
        .where((c) => c.kind == ChallengeKind.routine)
        .toList(growable: false);

    const milestoneShapes = [
      ExpressiveShape.cookie,
      ExpressiveShape.diamond,
      ExpressiveShape.sunburst,
      ExpressiveShape.clover,
      ExpressiveShape.arch,
      ExpressiveShape.flower,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      children: [
        Text(
          'Tantangan Hemat Hari Ini',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < frugal.length; i++) ...[
          _ChallengeCard(
            item: frugal[i],
            todayKey: todayKey,
            shape: ExpressiveShapePath.forIndex(i),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                'Rutinitas Finansial',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              'Tanpa penalti HP',
              style: theme.textTheme.labelSmall?.copyWith(
                color: semantic.surplus,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < routines.length; i++) ...[
          _ChallengeCard(
            item: routines[i],
            todayKey: todayKey,
            shape: ExpressiveShapePath.forIndex(i + 3),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 14),
        Text(
          'Financial Milestones (${ctrl.stats.unlockedMilestoneIds.length}/${MilestoneCatalog.all.length})',
          style: AppTypography.tabular(
            theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: MilestoneCatalog.all.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.38,
          ),
          itemBuilder: (context, idx) {
            final ms = MilestoneCatalog.all[idx];
            final unlocked = ctrl.stats.unlockedMilestoneIds.contains(ms.id);
            final shape = milestoneShapes[idx % milestoneShapes.length];
            return BentoCard(
              tone: unlocked
                  ? BentoCardTone.primaryContainer
                  : BentoCardTone.surfaceLow,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      ExpressiveShapeBadge(
                        shape: shape,
                        color: unlocked
                            ? semantic.pointsContainer
                            : scheme.surfaceContainerHighest,
                        size: 32,
                        spin: unlocked,
                        child: MsIcon(
                          unlocked ? AppSymbols.workspacePremium : AppSymbols.lock,
                          size: 16,
                          filled: unlocked,
                          color: unlocked
                              ? semantic.points
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${ms.requiredDays} Hari',
                          style: AppTypography.tabular(
                            theme.textTheme.labelMedium?.copyWith(
                              color: unlocked
                                  ? scheme.onPrimaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ms.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: unlocked
                          ? scheme.onPrimaryContainer
                          : scheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '+${ms.rewardPoints} Pts · +${ms.rewardXp} XP',
                    style: AppTypography.tabular(theme.textTheme.labelSmall),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.item,
    required this.todayKey,
    required this.shape,
  });

  final ChallengeItem item;
  final String todayKey;
  final ExpressiveShape shape;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final done = item.isCompletedOn(todayKey);

    return BentoCard(
      tone: done ? BentoCardTone.secondaryContainer : BentoCardTone.surfaceLow,
      padding: const EdgeInsets.all(14),
      onTap: done
          ? null
          : () async {
              HapticFeedback.lightImpact();
              final fb = await context
                  .read<CatasaController>()
                  .toggleChallengeForToday(item.id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(fb.message)),
              );
            },
      child: Row(
        children: [
          ExpressiveShapeBadge(
            shape: shape,
            color: done
                ? semantic.surplusContainer
                : scheme.surfaceContainerHighest,
            size: 38,
            child: MsIcon(
              done ? AppSymbols.checkCircle : AppSymbols.radioButtonUnchecked,
              color: done ? semantic.surplus : scheme.onSurfaceVariant,
              filled: done,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.description,
                    style: theme.textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: semantic.pointsContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '+${item.rewardPoints} Pts',
              style: AppTypography.tabular(
                theme.textTheme.labelSmall?.copyWith(
                  color: semantic.onPointsContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
