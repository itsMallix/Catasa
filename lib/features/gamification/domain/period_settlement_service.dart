import 'dart:math' as math;

import 'package:flutter_catasa/core/constants/game_constants.dart';
import 'package:flutter_catasa/core/utils/date_cycle_helper.dart';
import 'package:flutter_catasa/features/gamification/domain/budget_calculator.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:flutter_catasa/features/gamification/domain/game_engine_service.dart';

class SettlementBatchResult {
  const SettlementBatchResult({
    required this.stats,
    required this.records,
    required this.settledDailyCount,
    required this.settledWeeklyCount,
    required this.settledMonthlyCount,
    required this.totalPointsEarned,
    required this.totalXpEarned,
    required this.totalHpHealed,
    required this.newlyUnlockedMilestones,
  });

  final UserGameStats stats;
  final Map<String, BudgetPeriodRecord> records;
  final int settledDailyCount;
  final int settledWeeklyCount;
  final int settledMonthlyCount;
  final int totalPointsEarned;
  final int totalXpEarned;
  final int totalHpHealed;
  final List<MilestoneDef> newlyUnlockedMilestones;

  bool get hasAnyReward =>
      totalPointsEarned > 0 ||
      totalXpEarned > 0 ||
      totalHpHealed > 0 ||
      newlyUnlockedMilestones.isNotEmpty;
}

/// Idempotent Pure-Dart settlement engine for elapsed Daily, Weekly & Monthly periods.
///
/// Running [settlePendingPeriods] repeatedly on the same day is guaranteed to
/// produce zero duplicate rewards or penalties.
class PeriodSettlementService {
  const PeriodSettlementService({
    this.gameEngine = const GameEngineService(),
  });

  final GameEngineService gameEngine;

  SettlementBatchResult settlePendingPeriods({
    required DateTime now,
    required DateTime userCreatedAt,
    required List<TransactionModel> transactions,
    required BudgetConfig budgetConfig,
    required Map<String, BudgetPeriodRecord> existingRecords,
    required UserGameStats currentStats,
    int paydayDay = 1,
    int weekStartDay = DateTime.monday,
  }) {
    final records = Map<String, BudgetPeriodRecord>.from(existingRecords);
    var stats = currentStats;

    var settledDaily = 0;
    var settledWeekly = 0;
    var settledMonthly = 0;
    var totalPoints = 0;
    var totalXp = 0;
    var totalHpHealed = 0;
    final unlockedMilestones = <MilestoneDef>[];

    final today = DateCycleHelper.startOfDay(now);
    final createdDay = DateCycleHelper.startOfDay(userCreatedAt);
    final earliestDay = today.subtract(const Duration(days: 30));
    final scanStart =
        createdDay.isAfter(earliestDay) ? createdDay : earliestDay;

    // 1) Settle elapsed DAILY periods strictly before today.
    var cursor = scanStart;
    while (cursor.isBefore(today)) {
      final dKey = DateCycleHelper.dailyKey(cursor);
      final compKey = '${BudgetPeriodType.daily.id}:$dKey';
      final existing = records[compKey];

      if (existing == null || existing.status == PeriodRecordStatus.active) {
        final dayStart = DateCycleHelper.startOfDay(cursor);
        final dayEnd = DateCycleHelper.endOfDay(cursor);
        final spent = BudgetCalculator.sumBudgetedExpenses(
          transactions: transactions,
          start: dayStart,
          end: dayEnd,
        );
        final hasAnyTx = transactions.any(
          (tx) =>
              !tx.occurredAt.isBefore(dayStart) &&
              !tx.occurredAt.isAfter(dayEnd),
        );
        final noSpendConfirmed = existing?.noSpendConfirmed ?? false;
        final budgetModified = existing?.budgetModified ?? false;
        final limit = existing?.budgetLimit ?? budgetConfig.dailyLimit;

        if (!hasAnyTx && !noSpendConfirmed) {
          // Anti-Ghost-Day rule: no points, no streak boost.
          records[compKey] = (existing ??
                  BudgetPeriodRecord(
                    periodType: BudgetPeriodType.daily,
                    periodKey: dKey,
                    budgetLimit: limit,
                  ))
              .copyWith(
            totalSpent: spent,
            status: PeriodRecordStatus.settledGhost,
            settledAt: now,
          );
          stats = stats.copyWith(currentHealthyStreak: 0);
        } else if (limit > 0 && spent > limit) {
          records[compKey] = (existing ??
                  BudgetPeriodRecord(
                    periodType: BudgetPeriodType.daily,
                    periodKey: dKey,
                    budgetLimit: limit,
                  ))
              .copyWith(
            totalSpent: spent,
            status: PeriodRecordStatus.settledOverbudget,
            settledAt: now,
          );
          stats = stats.copyWith(
            currentHealthyStreak: 0,
            totalOverbudgetDays: stats.totalOverbudgetDays + 1,
          );
        } else {
          // Surplus / On-Budget Day!
          final nextStreak = stats.currentHealthyStreak + 1;
          final nextLongest =
              math.max(stats.longestHealthyStreak, nextStreak);
          final surplusRatio =
              limit > 0 ? ((limit - spent) / limit).clamp(0.0, 1.0) : 0.0;
          final rawBonus = math.min(
            GameConstants.dailyMaxSurplusBonus,
            (surplusRatio * 25).floor(),
          );
          // Budget Lock Rule: modified mid-period budget forfeits surplus bonus.
          final baseAndBonus = GameConstants.dailyBasePoints +
              (budgetModified ? 0 : rawBonus);
          final multiplier = GameConstants.streakMultiplier(
            nextStreak,
            isRecoveryMode: stats.isRecoveryMode,
          );
          final earnedPts = (baseAndBonus * multiplier).round();
          const earnedXp = GameConstants.dailyXpReward;

          // Accelerated HP regen during Recovery Mode (Opsi 4)!
          final hpHeal = stats.isRecoveryMode
              ? (noSpendConfirmed && spent == 0
                  ? GameConstants.recoveryNoSpendHeal
                  : GameConstants.recoveryDailyOnBudgetHeal)
              : GameConstants.dailyNormalHpRegen;

          final hpBefore = stats.hp;
          final granted = gameEngine.grantReward(
            stats: stats.copyWith(
              currentHealthyStreak: nextStreak,
              longestHealthyStreak: nextLongest,
              totalSurplusDays: stats.totalSurplusDays + 1,
            ),
            points: earnedPts,
            xp: earnedXp,
            hpHeal: hpHeal,
          );
          stats = granted.stats;

          totalPoints += earnedPts;
          totalXp += earnedXp;
          totalHpHealed += math.max(0, stats.hp - hpBefore);
          settledDaily += 1;

          records[compKey] = (existing ??
                  BudgetPeriodRecord(
                    periodType: BudgetPeriodType.daily,
                    periodKey: dKey,
                    budgetLimit: limit,
                  ))
              .copyWith(
            totalSpent: spent,
            pointsAwarded: earnedPts,
            xpAwarded: earnedXp,
            status: PeriodRecordStatus.settledSurplus,
            settledAt: now,
          );

          // Check newly unlocked milestones
          for (final milestone in MilestoneCatalog.all) {
            if (nextStreak >= milestone.requiredDays &&
                !stats.unlockedMilestoneIds.contains(milestone.id)) {
              final msGrant = gameEngine.grantReward(
                stats: stats.copyWith(
                  unlockedMilestoneIds: [
                    ...stats.unlockedMilestoneIds,
                    milestone.id,
                  ],
                ),
                points: milestone.rewardPoints,
                xp: milestone.rewardXp,
              );
              stats = msGrant.stats;
              totalPoints += milestone.rewardPoints;
              totalXp += milestone.rewardXp;
              unlockedMilestones.add(milestone);
            }
          }
        }
      }

      cursor = cursor.add(const Duration(days: 1));
    }

    // 2) Settle the immediately preceding WEEKLY period if it ended before current week.
    final currentWeekStart =
        DateCycleHelper.startOfWeek(today, weekStartDay: weekStartDay);
    final prevWeekDay = currentWeekStart.subtract(const Duration(days: 1));
    if (!DateCycleHelper.startOfWeek(prevWeekDay, weekStartDay: weekStartDay)
        .isBefore(createdDay.subtract(const Duration(days: 6)))) {
      final wKey =
          DateCycleHelper.weeklyKey(prevWeekDay, weekStartDay: weekStartDay);
      final compKey = '${BudgetPeriodType.weekly.id}:$wKey';
      final existing = records[compKey];

      if (existing == null || existing.status == PeriodRecordStatus.active) {
        final wStart = DateCycleHelper.startOfWeek(
          prevWeekDay,
          weekStartDay: weekStartDay,
        );
        final wEnd = DateCycleHelper.endOfWeek(
          prevWeekDay,
          weekStartDay: weekStartDay,
        );
        final spent = BudgetCalculator.sumBudgetedExpenses(
          transactions: transactions,
          start: wStart,
          end: wEnd,
        );
        final activeDays = _countActiveDays(
          start: wStart,
          end: wEnd,
          transactions: transactions,
          records: records,
        );
        final limit = existing?.budgetLimit ?? budgetConfig.weeklyLimit;
        final budgetModified = existing?.budgetModified ?? false;

        if (activeDays < GameConstants.weeklyMinActiveDays) {
          records[compKey] = (existing ??
                  BudgetPeriodRecord(
                    periodType: BudgetPeriodType.weekly,
                    periodKey: wKey,
                    budgetLimit: limit,
                  ))
              .copyWith(
            totalSpent: spent,
            status: PeriodRecordStatus.settledGhost,
            settledAt: now,
          );
        } else if (limit > 0 && spent > limit) {
          records[compKey] = (existing ??
                  BudgetPeriodRecord(
                    periodType: BudgetPeriodType.weekly,
                    periodKey: wKey,
                    budgetLimit: limit,
                  ))
              .copyWith(
            totalSpent: spent,
            status: PeriodRecordStatus.settledOverbudget,
            settledAt: now,
          );
        } else if (limit > 0) {
          final surplusRatio = ((limit - spent) / limit).clamp(0.0, 1.0);
          final bonus = budgetModified
              ? 0
              : math.min(
                  GameConstants.weeklyMaxSurplusBonus,
                  (surplusRatio * 60).floor(),
                );
          final earnedPts = GameConstants.weeklyBasePoints + bonus;
          const earnedXp = GameConstants.weeklyXpReward;
          final hpBefore = stats.hp;
          stats = gameEngine
              .grantReward(
                stats: stats,
                points: earnedPts,
                xp: earnedXp,
                hpHeal: GameConstants.weeklyHpRegen,
              )
              .stats;

          totalPoints += earnedPts;
          totalXp += earnedXp;
          totalHpHealed += math.max(0, stats.hp - hpBefore);
          settledWeekly += 1;

          records[compKey] = (existing ??
                  BudgetPeriodRecord(
                    periodType: BudgetPeriodType.weekly,
                    periodKey: wKey,
                    budgetLimit: limit,
                  ))
              .copyWith(
            totalSpent: spent,
            pointsAwarded: earnedPts,
            xpAwarded: earnedXp,
            status: PeriodRecordStatus.settledSurplus,
            settledAt: now,
          );
        }
      }
    }

    // 3) Settle the immediately preceding MONTHLY payday cycle if finished.
    final currentMonthCycle =
        DateCycleHelper.monthlyCycle(today, paydayDay: paydayDay);
    final prevMonthEndDay =
        currentMonthCycle.start.subtract(const Duration(days: 1));
    final prevCycle =
        DateCycleHelper.monthlyCycle(prevMonthEndDay, paydayDay: paydayDay);
    if (!prevCycle.end.isBefore(createdDay)) {
      final compKey = '${BudgetPeriodType.monthly.id}:${prevCycle.key}';
      final existing = records[compKey];

      if (existing == null || existing.status == PeriodRecordStatus.active) {
        final spent = BudgetCalculator.sumBudgetedExpenses(
          transactions: transactions,
          start: prevCycle.start,
          end: prevCycle.end,
        );
        final activeDays = _countActiveDays(
          start: prevCycle.start,
          end: prevCycle.end,
          transactions: transactions,
          records: records,
        );
        final limit = existing?.budgetLimit ?? budgetConfig.monthlyLimit;
        final budgetModified = existing?.budgetModified ?? false;

        if (activeDays < GameConstants.monthlyMinActiveDays) {
          records[compKey] = (existing ??
                  BudgetPeriodRecord(
                    periodType: BudgetPeriodType.monthly,
                    periodKey: prevCycle.key,
                    budgetLimit: limit,
                  ))
              .copyWith(
            totalSpent: spent,
            status: PeriodRecordStatus.settledGhost,
            settledAt: now,
          );
        } else if (limit > 0 && spent > limit) {
          records[compKey] = (existing ??
                  BudgetPeriodRecord(
                    periodType: BudgetPeriodType.monthly,
                    periodKey: prevCycle.key,
                    budgetLimit: limit,
                  ))
              .copyWith(
            totalSpent: spent,
            status: PeriodRecordStatus.settledOverbudget,
            settledAt: now,
          );
        } else if (limit > 0) {
          final surplusRatio = ((limit - spent) / limit).clamp(0.0, 1.0);
          final bonus = budgetModified
              ? 0
              : math.min(
                  GameConstants.monthlyMaxSurplusBonus,
                  (surplusRatio * 180).floor(),
                );
          final earnedPts = GameConstants.monthlyBasePoints + bonus;
          const earnedXp = GameConstants.monthlyXpReward;
          final hpBefore = stats.hp;
          stats = gameEngine
              .grantReward(
                stats: stats,
                points: earnedPts,
                xp: earnedXp,
                hpHeal: GameConstants.monthlyHpRegen,
              )
              .stats;

          totalPoints += earnedPts;
          totalXp += earnedXp;
          totalHpHealed += math.max(0, stats.hp - hpBefore);
          settledMonthly += 1;

          records[compKey] = (existing ??
                  BudgetPeriodRecord(
                    periodType: BudgetPeriodType.monthly,
                    periodKey: prevCycle.key,
                    budgetLimit: limit,
                  ))
              .copyWith(
            totalSpent: spent,
            pointsAwarded: earnedPts,
            xpAwarded: earnedXp,
            status: PeriodRecordStatus.settledSurplus,
            settledAt: now,
          );
        }
      }
    }

    return SettlementBatchResult(
      stats: stats,
      records: records,
      settledDailyCount: settledDaily,
      settledWeeklyCount: settledWeekly,
      settledMonthlyCount: settledMonthly,
      totalPointsEarned: totalPoints,
      totalXpEarned: totalXp,
      totalHpHealed: totalHpHealed,
      newlyUnlockedMilestones: unlockedMilestones,
    );
  }

  int _countActiveDays({
    required DateTime start,
    required DateTime end,
    required List<TransactionModel> transactions,
    required Map<String, BudgetPeriodRecord> records,
  }) {
    final activeKeys = <String>{};
    for (final tx in transactions) {
      if (!tx.occurredAt.isBefore(start) && !tx.occurredAt.isAfter(end)) {
        activeKeys.add(DateCycleHelper.dailyKey(tx.occurredAt));
      }
    }
    var day = DateCycleHelper.startOfDay(start);
    final lastDay = DateCycleHelper.startOfDay(end);
    while (!day.isAfter(lastDay)) {
      final dKey = DateCycleHelper.dailyKey(day);
      final rec = records['${BudgetPeriodType.daily.id}:$dKey'];
      if (rec != null && rec.noSpendConfirmed) {
        activeKeys.add(dKey);
      }
      day = day.add(const Duration(days: 1));
    }
    return activeKeys.length;
  }
}
