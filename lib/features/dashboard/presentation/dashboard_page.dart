import 'package:flutter/services.dart';
import 'package:flutter_catasa/core/theme/app_typography.dart';
import 'package:flutter_catasa/core/theme/semantic_colors.dart';
import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/core/utils/category_icon_registry.dart';
import 'package:flutter_catasa/core/utils/currency_formatter.dart';
import 'package:flutter_catasa/core/utils/date_cycle_helper.dart';
import 'package:flutter_catasa/core/widgets/bento_card.dart';
import 'package:flutter_catasa/core/widgets/bento_metric_tile.dart';
import 'package:flutter_catasa/core/widgets/expressive_shapes.dart';
import 'package:flutter_catasa/features/budgets/presentation/budget_settings_page.dart';
import 'package:flutter_catasa/features/companions/presentation/bento_habitat_card.dart';
import 'package:flutter_catasa/features/gamification/domain/budget_calculator.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:flutter_catasa/features/gamification/presentation/catasa_controller.dart';
import 'package:flutter_catasa/features/gamification/presentation/recovery_sheets.dart';
import 'package:flutter_catasa/features/rewards/presentation/reward_vault_page.dart';
import 'package:flutter_catasa/features/transactions/presentation/quick_add_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.onNavigateToTransactions,
  });

  final VoidCallback onNavigateToTransactions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final ctrl = context.watch<CatasaController>();
    final hidden = ctrl.profile.hideBalanceMode;

    final daily = ctrl.dailySummary;
    final weekly = ctrl.weeklySummary;
    final monthly = ctrl.monthlySummary;
    final recent = ctrl.transactions.take(5).toList(growable: false);
    final banner = ctrl.pendingSettlementBanner;

    Color statusColor(BudgetHealthStatus s) => switch (s) {
          BudgetHealthStatus.safe => semantic.surplus,
          BudgetHealthStatus.warning => semantic.warning,
          BudgetHealthStatus.overbudget => semantic.danger,
        };

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          children: [
            // Tile 1: Hero Cozy Illustrated Habitat & Health Card
            BentoHabitatCard(
              displayName: ctrl.profile.displayName,
              companionId: ctrl.profile.activeCompanionId,
              companionName: ctrl.profile.effectiveCompanionName,
              habitatId: ctrl.profile.activeHabitatId,
              mood: ctrl.companionMood,
              hp: ctrl.stats.hp,
              maxHp: ctrl.stats.maxHp,
              level: ctrl.stats.level,
              xp: ctrl.stats.xp,
              xpToNextLevel: ctrl.stats.xpToNextLevel,
              points: ctrl.stats.points,
              healthyStreak: ctrl.stats.currentHealthyStreak,
              isRecoveryMode: ctrl.stats.isRecoveryMode,
              recoveryReflectionClaimed: ctrl.stats.recoveryReflectionClaimed,
              budgetShieldCount: ctrl.stats.budgetShieldCount,
              hideBalance: hidden,
              onToggleHideBalance: ctrl.toggleHideBalance,
              onTapPoints: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RewardVaultPage()),
                );
              },
              onTapHabitat: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const RewardVaultPage(
                      initialCategory: RewardCategory.habitat,
                    ),
                  ),
                );
              },
              onTapReflection: () => showRecoveryReflectionSheet(context),
              onTapBailout: () => showInstantBailoutSheet(context),
            ),

            // Optional Settlement Celebration Banner
            if (banner != null) ...[
              const SizedBox(height: 12),
              BentoCard(
                tone: BentoCardTone.primaryContainer,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    ExpressiveShapeBadge(
                      shape: ExpressiveShape.sunburst,
                      color: scheme.surface.withValues(alpha: 0.72),
                      size: 40,
                      spin: true,
                      child: MsIcon(
                        AppSymbols.celebration,
                        size: 20,
                        filled: true,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Surplus periode kemarin cair!',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '+${banner.totalPointsEarned} Pts · +${banner.totalXpEarned} XP'
                            '${banner.totalHpHealed > 0 ? ' · +${banner.totalHpHealed} HP' : ''}',
                            style: AppTypography.tabular(
                              theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: ctrl.dismissSettlementBanner,
                      icon: MsIcon(
                        AppSymbols.close,
                        size: 18,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Optional Smart Budget Calibration Tip
            if (ctrl.shouldSuggestBudgetCalibration) ...[
              const SizedBox(height: 12),
              BentoCard(
                tone: BentoCardTone.tertiaryContainer,
                padding: const EdgeInsets.all(14),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const BudgetSettingsPage(),
                    ),
                  );
                },
                child: Row(
                  children: [
                    ExpressiveShapeBadge(
                      shape: ExpressiveShape.diamond,
                      color: scheme.surface.withValues(alpha: 0.65),
                      size: 38,
                      child: MsIcon(
                        AppSymbols.tune,
                        size: 18,
                        color: scheme.onTertiaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Kamu beberapa kali merasa budget terlalu ketat. Yuk kalibrasi ulang biar lebih nyaman.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onTertiaryContainer,
                        ),
                      ),
                    ),
                    MsIcon(
                      AppSymbols.chevronRight,
                      color: scheme.onTertiaryContainer,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),

            // Tile 2: Triple Budget Pulse with Expressive Wavy Bar + Liquid Gauges!
            BentoCard(
              tone: BentoCardTone.surfaceLow,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const BudgetSettingsPage(),
                  ),
                );
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Sisa Budget Hari Ini',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor(daily.status).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          daily.status.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: statusColor(daily.status),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      CurrencyFormatter.formatIdr(
                        daily.remaining,
                        hidden: hidden,
                      ),
                      style: AppTypography.tabular(
                        theme.textTheme.headlineLarge?.copyWith(
                          color: daily.isOverbudget
                              ? semantic.danger
                              : scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Terpakai ${CurrencyFormatter.formatIdr(daily.spent, hidden: hidden)} dari ${CurrencyFormatter.formatIdr(daily.limit, hidden: hidden)}',
                    style: AppTypography.tabular(theme.textTheme.bodySmall),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  ExpressiveWavyProgressBar(
                    value: daily.clampedProgress,
                    color: statusColor(daily.status),
                    height: 14,
                    showThumb: true,
                  ),
                  const SizedBox(height: 14),
                  // Expressive Liquid Gauge Sub-Tiles (Clover for Weekly, Arch for Monthly!)
                  Row(
                    children: [
                      Expanded(
                        child: _ExpressiveBudgetLiquidTile(
                          summary: weekly,
                          shape: ExpressiveShape.clover,
                          color: statusColor(weekly.status),
                          hidden: hidden,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ExpressiveBudgetLiquidTile(
                          summary: monthly,
                          shape: ExpressiveShape.arch,
                          color: statusColor(monthly.status),
                          hidden: hidden,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Tile 3: 2-Column Quick Bento Summary (Diamond & Sunburst/Cookie shapes!)
            Row(
              children: [
                Expanded(
                  child: BentoMetricTile(
                    label: 'Total Saldo',
                    value: CurrencyFormatter.formatIdr(
                      ctrl.totalBalance,
                      compact: ctrl.totalBalance.abs() >= 10000000,
                      hidden: hidden,
                    ),
                    subtitle: '${ctrl.wallets.length} dompet aktif',
                    icon: AppSymbols.accountBalanceWallet,
                    shape: ExpressiveShape.diamond,
                    iconBackgroundColor: scheme.primaryContainer,
                    iconColor: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ctrl.todayExpense == 0
                      ? _NoSpendTile(
                          confirmed: ctrl.hasConfirmedNoSpendToday,
                          onConfirm: () async {
                            HapticFeedback.lightImpact();
                            final fb = await ctrl.confirmNoSpendToday();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(fb.message)),
                            );
                          },
                        )
                      : BentoMetricTile(
                          label: 'Keluar Hari Ini',
                          value: CurrencyFormatter.formatIdr(
                            ctrl.todayExpense,
                            compact: ctrl.todayExpense >= 10000000,
                            hidden: hidden,
                          ),
                          subtitle: ctrl.todayIncome > 0
                              ? 'Masuk ${CurrencyFormatter.formatIdr(ctrl.todayIncome, compact: true, hidden: hidden)}'
                              : 'Tetap jaga ritme ya',
                          icon: AppSymbols.shoppingBag,
                          shape: ExpressiveShape.cookie,
                          iconBackgroundColor: semantic.warningContainer,
                          iconColor: semantic.onWarningContainer,
                        ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Tile 4: Recent Transactions with Varied Expressive Category Shapes
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Transaksi Terbaru',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onNavigateToTransactions,
                  child: const Text('Lihat Semua'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (recent.isEmpty)
              BentoCard(
                tone: BentoCardTone.surfaceLow,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 22,
                ),
                child: Column(
                  children: [
                    ExpressiveShapeBadge(
                      shape: ExpressiveShape.arch,
                      color: scheme.secondaryContainer,
                      size: 52,
                      child: MsIcon(
                        AppSymbols.receiptLong,
                        size: 26,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Belum ada catatan transaksi',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tekan tombol "+ Catat" di kanan bawah untuk mencatat transaksi pertamamu.',
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              BentoCard(
                tone: BentoCardTone.surfaceLow,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    for (var i = 0; i < recent.length; i++) ...[
                      if (i > 0) const Divider(indent: 66, endIndent: 16),
                      _TransactionRowItem(
                        tx: recent[i],
                        hidden: hidden,
                        onTap: () => showQuickAddTransactionSheet(
                          context,
                          existing: recent[i],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ExpressiveBudgetLiquidTile extends StatelessWidget {
  const _ExpressiveBudgetLiquidTile({
    required this.summary,
    required this.shape,
    required this.color,
    required this.hidden,
  });

  final BudgetSummary summary;
  final ExpressiveShape shape;
  final Color color;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final remainingPct = (1.0 - summary.clampedProgress).clamp(0.08, 0.96);

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          ExpressiveLiquidGauge(
            shape: shape,
            percent: remainingPct,
            fillColor: color,
            backgroundColor: scheme.surface.withValues(alpha: 0.72),
            size: 44,
            child: Text(
              '${(summary.usageRatio * 100).round()}%',
              style: AppTypography.tabular(
                theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: remainingPct > 0.55
                      ? scheme.surface
                      : scheme.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary.periodType.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    CurrencyFormatter.formatIdr(
                      summary.remaining,
                      compact: summary.remaining.abs() >= 1000000,
                      hidden: hidden,
                    ),
                    style: AppTypography.tabular(
                      theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoSpendTile extends StatelessWidget {
  const _NoSpendTile({
    required this.confirmed,
    required this.onConfirm,
  });

  final bool confirmed;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return BentoCard(
      tone: confirmed
          ? BentoCardTone.secondaryContainer
          : BentoCardTone.surfaceLow,
      padding: const EdgeInsets.all(16),
      onTap: confirmed ? null : onConfirm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ExpressiveShapeBadge(
                shape: ExpressiveShape.sunburst,
                color: semantic.surplusContainer,
                size: 38,
                spin: confirmed,
                child: MsIcon(
                  confirmed ? AppSymbols.verified : AppSymbols.eco,
                  size: 19,
                  filled: true,
                  color: semantic.surplus,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'No-Spend Day',
                  style: theme.textTheme.labelMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            confirmed ? 'Terkonfirmasi!' : 'Tap Konfirmasi',
            style: theme.textTheme.titleMedium?.copyWith(
              color: semantic.surplus,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            confirmed ? 'Siap panen surplus besok' : 'Belum jajan hari ini?',
            style: theme.textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _TransactionRowItem extends StatelessWidget {
  const _TransactionRowItem({
    required this.tx,
    required this.hidden,
    required this.onTap,
  });

  final TransactionModel tx;
  final bool hidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final ctrl = context.read<CatasaController>();
    final cat = ctrl.categoryById(tx.categoryId);
    final wallet = ctrl.walletById(tx.walletId);

    final isIncome = tx.type == TransactionType.income;
    final isTransfer = tx.type == TransactionType.transfer;

    final amountColor = isIncome
        ? semantic.surplus
        : (isTransfer ? scheme.primary : scheme.onSurface);

    final amountText = CurrencyFormatter.formatIdr(
      isIncome ? tx.amount : (isTransfer ? tx.amount : -tx.amount),
      showSign: isIncome,
      hidden: hidden,
    );

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: ExpressiveShapeBadge(
        shape: CategoryIconRegistry.shapeFor(cat.iconKey),
        color: isIncome
            ? semantic.surplusContainer
            : scheme.secondaryContainer,
        size: 44,
        child: MsIcon(
          CategoryIconRegistry.iconFor(cat.iconKey),
          size: 20,
          filled: true,
          color: isIncome
              ? semantic.onSurplusContainer
              : scheme.onSecondaryContainer,
        ),
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              tx.note.isNotEmpty ? tx.note : cat.name,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (tx.isShielded) ...[
            const SizedBox(width: 6),
            MsIcon(
              AppSymbols.shield,
              size: 14,
              filled: true,
              color: semantic.surplus,
            ),
          ],
        ],
      ),
      subtitle: Text(
        '${cat.name} · ${wallet.name} · ${DateCycleHelper.formatTime(tx.occurredAt)}',
        style: theme.textTheme.bodySmall,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        amountText,
        style: AppTypography.tabular(
          theme.textTheme.titleSmall?.copyWith(
            color: amountColor,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
