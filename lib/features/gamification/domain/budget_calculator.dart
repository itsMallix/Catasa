import 'package:flutter_catasa/core/constants/game_constants.dart';
import 'package:flutter_catasa/core/utils/date_cycle_helper.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';

class BudgetSummary {
  const BudgetSummary({
    required this.periodType,
    required this.periodKey,
    required this.limit,
    required this.spent,
    required this.remaining,
    required this.usageRatio,
    required this.overRatio,
    required this.status,
  });

  final BudgetPeriodType periodType;
  final String periodKey;
  final int limit;
  final int spent;
  final int remaining;
  final double usageRatio;
  final double overRatio;
  final BudgetHealthStatus status;

  bool get isOverbudget => status == BudgetHealthStatus.overbudget;
  double get clampedProgress => usageRatio.clamp(0.0, 1.0);
}

/// Pure-Dart budget aggregation, status, auto-split & overbudget penalty engine.
class BudgetCalculator {
  BudgetCalculator._();

  /// Suggests rounded weekly and daily limits from a monthly budget.
  static ({int weekly, int daily}) smartAutoSplit({
    required int monthlyBudget,
    int daysInCycle = 30,
  }) {
    if (monthlyBudget <= 0) return (weekly: 0, daily: 0);
    final safeDays = daysInCycle.clamp(28, 31);
    final rawDaily = (monthlyBudget / safeDays).round();
    final rawWeekly = (monthlyBudget / 4.33).round();
    return (
      weekly: _roundToNearest(rawWeekly, 5000),
      daily: _roundToNearest(rawDaily, 1000),
    );
  }

  static int _roundToNearest(int value, int step) {
    if (value <= step) return value;
    return ((value / step).round()) * step;
  }

  /// Sums non-shielded [TransactionType.expense] amounts within `[start, end]`.
  static int sumBudgetedExpenses({
    required List<TransactionModel> transactions,
    required DateTime start,
    required DateTime end,
  }) {
    var total = 0;
    for (final tx in transactions) {
      if (tx.type != TransactionType.expense) continue;
      if (tx.isShielded) continue;
      if (!tx.occurredAt.isBefore(start) && !tx.occurredAt.isAfter(end)) {
        total += tx.amount;
      }
    }
    return total;
  }

  /// Evaluates budget consumption summary for a given [periodType] at [referenceDate].
  static BudgetSummary summarizePeriod({
    required BudgetPeriodType periodType,
    required List<TransactionModel> transactions,
    required int budgetLimit,
    required DateTime referenceDate,
    int paydayDay = 1,
    int weekStartDay = DateTime.monday,
  }) {
    late final DateTime start;
    late final DateTime end;
    late final String key;

    switch (periodType) {
      case BudgetPeriodType.daily:
        start = DateCycleHelper.startOfDay(referenceDate);
        end = DateCycleHelper.endOfDay(referenceDate);
        key = DateCycleHelper.dailyKey(referenceDate);
      case BudgetPeriodType.weekly:
        start = DateCycleHelper.startOfWeek(
          referenceDate,
          weekStartDay: weekStartDay,
        );
        end = DateCycleHelper.endOfWeek(
          referenceDate,
          weekStartDay: weekStartDay,
        );
        key = DateCycleHelper.weeklyKey(
          referenceDate,
          weekStartDay: weekStartDay,
        );
      case BudgetPeriodType.monthly:
        final cycle = DateCycleHelper.monthlyCycle(
          referenceDate,
          paydayDay: paydayDay,
        );
        start = cycle.start;
        end = cycle.end;
        key = cycle.key;
    }

    final spent = sumBudgetedExpenses(
      transactions: transactions,
      start: start,
      end: end,
    );

    return fromTotals(
      periodType: periodType,
      periodKey: key,
      limit: budgetLimit,
      spent: spent,
    );
  }

  static BudgetSummary fromTotals({
    required BudgetPeriodType periodType,
    required String periodKey,
    required int limit,
    required int spent,
  }) {
    final remaining = limit - spent;
    final usageRatio = limit > 0 ? spent / limit : 0.0;
    final overRatio = (limit > 0 && spent > limit) ? (spent - limit) / limit : 0.0;

    late final BudgetHealthStatus status;
    if (limit > 0 && spent > limit) {
      status = BudgetHealthStatus.overbudget;
    } else if (limit > 0 && usageRatio >= GameConstants.warningRatioThreshold) {
      status = BudgetHealthStatus.warning;
    } else {
      status = BudgetHealthStatus.safe;
    }

    return BudgetSummary(
      periodType: periodType,
      periodKey: periodKey,
      limit: limit,
      spent: spent,
      remaining: remaining,
      usageRatio: usageRatio,
      overRatio: overRatio,
      status: status,
    );
  }

  /// Proportional target HP penalty for the given period's overbudget tier.
  ///
  /// Daily:
  /// - `0% < over <= 20%`  -> 5 HP
  /// - `20% < over <= 50%` -> 12 HP
  /// - `50% < over <= 100%`-> 20 HP
  /// - `over > 100%`       -> 30 HP
  ///
  /// Weekly:
  /// - `0% < over <= 25%`  -> 10 HP
  /// - `over > 25%`        -> 20 HP
  ///
  /// Monthly:
  /// - `0% < over <= 25%`  -> 20 HP
  /// - `over > 25%`        -> 35 HP
  static int targetOverbudgetPenalty({
    required BudgetPeriodType periodType,
    required int budgetLimit,
    required int totalSpent,
  }) {
    if (budgetLimit <= 0 || totalSpent <= budgetLimit) return 0;
    final overRatio = (totalSpent - budgetLimit) / budgetLimit;

    switch (periodType) {
      case BudgetPeriodType.daily:
        if (overRatio <= 0.20) return 5;
        if (overRatio <= 0.50) return 12;
        if (overRatio <= 1.00) return 20;
        return 30;
      case BudgetPeriodType.weekly:
        if (overRatio <= 0.25) return 10;
        return 20;
      case BudgetPeriodType.monthly:
        if (overRatio <= 0.25) return 20;
        return 35;
    }
  }
}
