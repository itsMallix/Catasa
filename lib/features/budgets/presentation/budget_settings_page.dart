import 'package:flutter/services.dart';
import 'package:flutter_catasa/core/theme/app_typography.dart';
import 'package:flutter_catasa/core/theme/semantic_colors.dart';
import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/core/utils/currency_formatter.dart';
import 'package:flutter_catasa/core/utils/date_cycle_helper.dart';
import 'package:flutter_catasa/core/widgets/bento_card.dart';
import 'package:flutter_catasa/core/widgets/expressive_shapes.dart';
import 'package:flutter_catasa/features/gamification/domain/budget_calculator.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:flutter_catasa/features/gamification/presentation/catasa_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class BudgetSettingsPage extends StatefulWidget {
  const BudgetSettingsPage({super.key});

  @override
  State<BudgetSettingsPage> createState() => _BudgetSettingsPageState();
}

class _BudgetSettingsPageState extends State<BudgetSettingsPage> {
  late TextEditingController _dailyCtrl;
  late TextEditingController _weeklyCtrl;
  late TextEditingController _monthlyCtrl;
  late int _paydayDay;

  @override
  void initState() {
    super.initState();
    final ctrl = context.read<CatasaController>();
    _dailyCtrl =
        TextEditingController(text: ctrl.budgetConfig.dailyLimit.toString());
    _weeklyCtrl =
        TextEditingController(text: ctrl.budgetConfig.weeklyLimit.toString());
    _monthlyCtrl =
        TextEditingController(text: ctrl.budgetConfig.monthlyLimit.toString());
    _paydayDay = ctrl.profile.paydayDay;
  }

  @override
  void dispose() {
    _dailyCtrl.dispose();
    _weeklyCtrl.dispose();
    _monthlyCtrl.dispose();
    super.dispose();
  }

  void _autoSplit() {
    HapticFeedback.selectionClick();
    final monthly = CurrencyFormatter.parseIdr(_monthlyCtrl.text);
    final days = DateCycleHelper.daysInMonthlyCycle(
      DateTime.now(),
      paydayDay: _paydayDay,
    );
    final split = BudgetCalculator.smartAutoSplit(
      monthlyBudget: monthly,
      daysInCycle: days,
    );
    setState(() {
      _weeklyCtrl.text = split.weekly.toString();
      _dailyCtrl.text = split.daily.toString();
    });
  }

  Future<void> _save() async {
    final daily = CurrencyFormatter.parseIdr(_dailyCtrl.text);
    final weekly = CurrencyFormatter.parseIdr(_weeklyCtrl.text);
    final monthly = CurrencyFormatter.parseIdr(_monthlyCtrl.text);
    if (daily <= 0 || weekly <= 0 || monthly <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua batas budget harus lebih dari Rp 0.'),
        ),
      );
      return;
    }
    HapticFeedback.lightImpact();
    final fb = await context.read<CatasaController>().updateBudgets(
          dailyLimit: daily,
          weeklyLimit: weekly,
          monthlyLimit: monthly,
          paydayDay: _paydayDay,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(fb.message)),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final ctrl = context.watch<CatasaController>();
    final settledRecords = ctrl.periodRecords.values
        .where((r) => r.status != PeriodRecordStatus.active)
        .toList()
      ..sort((a, b) => (b.settledAt ?? DateTime(2000))
          .compareTo(a.settledAt ?? DateTime(2000)));

    return Scaffold(
      appBar: AppBar(title: const Text('Atur Budget 3-Lapis')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          BentoCard(
            tone: BentoCardTone.surfaceLow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Status Periode Aktif',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                _ActiveBudgetLine(summary: ctrl.dailySummary),
                const SizedBox(height: 10),
                _ActiveBudgetLine(summary: ctrl.weeklySummary),
                const SizedBox(height: 10),
                _ActiveBudgetLine(summary: ctrl.monthlySummary),
              ],
            ),
          ),
          const SizedBox(height: 12),

          BentoCard(
            tone: BentoCardTone.surfaceLow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sesuaikan Batas Anggaran',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Aturan Fair Play: menaikkan budget di tengah periode menandai periode aktif sebagai disesuaikan (bonus surplus berlaku penuh di siklus berikutnya).',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _monthlyCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Budget Bulanan (Rp)',
                    prefixIcon: MsIcon(AppSymbols.calendarMonth),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonalIcon(
                    onPressed: _autoSplit,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 38),
                    ),
                    icon: const MsIcon(AppSymbols.autoFixHigh, size: 16),
                    label: const Text('Smart Auto-Split'),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _weeklyCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Budget Mingguan (Rp)',
                    prefixIcon: MsIcon(AppSymbols.dateRange),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _dailyCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Budget Harian (Rp)',
                    prefixIcon: MsIcon(AppSymbols.today),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tanggal Gajian (Siklus Bulanan)',
                        style: theme.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Tgl $_paydayDay',
                      style: AppTypography.tabular(
                        theme.textTheme.titleSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                Slider(
                  min: 1,
                  max: 31,
                  divisions: 30,
                  value: _paydayDay.toDouble(),
                  onChanged: (v) => setState(() => _paydayDay = v.round()),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _save,
                    child: const Text('Simpan Pengaturan Budget'),
                  ),
                ),
              ],
            ),
          ),

          if (settledRecords.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Riwayat Siklus Budget',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            for (final rec in settledRecords.take(10)) ...[
              BentoCard(
                tone: BentoCardTone.surfaceLow,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    ExpressiveShapeBadge(
                      shape: rec.status == PeriodRecordStatus.settledSurplus
                          ? ExpressiveShape.sunburst
                          : (rec.status == PeriodRecordStatus.settledOverbudget
                              ? ExpressiveShape.diamond
                              : ExpressiveShape.arch),
                      color: rec.status == PeriodRecordStatus.settledSurplus
                          ? semantic.surplusContainer
                          : (rec.status == PeriodRecordStatus.settledOverbudget
                              ? semantic.dangerContainer
                              : scheme.surfaceContainerHighest),
                      size: 40,
                      child: MsIcon(
                        rec.status == PeriodRecordStatus.settledSurplus
                            ? AppSymbols.checkCircle
                            : (rec.status == PeriodRecordStatus.settledOverbudget
                                ? AppSymbols.error
                                : AppSymbols.bedtime),
                        size: 20,
                        filled: true,
                        color: rec.status == PeriodRecordStatus.settledSurplus
                            ? semantic.surplus
                            : (rec.status == PeriodRecordStatus.settledOverbudget
                                ? semantic.danger
                                : scheme.onSurfaceVariant),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${rec.periodType.label} · ${rec.periodKey}',
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            'Terpakai ${CurrencyFormatter.formatIdr(rec.totalSpent)} / ${CurrencyFormatter.formatIdr(rec.budgetLimit)}',
                            style: AppTypography.tabular(theme.textTheme.bodySmall),
                          ),
                        ],
                      ),
                    ),
                    if (rec.pointsAwarded > 0)
                      Text(
                        '+${rec.pointsAwarded} Pts',
                        style: AppTypography.tabular(
                          theme.textTheme.labelMedium?.copyWith(
                            color: semantic.points,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }
}

class _ActiveBudgetLine extends StatelessWidget {
  const _ActiveBudgetLine({required this.summary});

  final BudgetSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final color = switch (summary.status) {
      BudgetHealthStatus.safe => semantic.surplus,
      BudgetHealthStatus.warning => semantic.warning,
      BudgetHealthStatus.overbudget => semantic.danger,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(summary.periodType.label, style: theme.textTheme.labelLarge),
            ),
            Text(
              '${CurrencyFormatter.formatIdr(summary.spent, compact: true)} / ${CurrencyFormatter.formatIdr(summary.limit, compact: true)}',
              style: AppTypography.tabular(
                theme.textTheme.labelMedium?.copyWith(color: color),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ExpressiveWavyProgressBar(
          value: summary.clampedProgress,
          color: color,
          height: 11,
          showThumb: false,
        ),
      ],
    );
  }
}
