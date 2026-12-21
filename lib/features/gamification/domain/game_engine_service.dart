import 'package:flutter_catasa/core/constants/game_constants.dart';
import 'package:flutter_catasa/features/companions/domain/companion_models.dart';
import 'package:flutter_catasa/features/gamification/domain/budget_calculator.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';

class ActiveBudgetEvaluationResult {
  const ActiveBudgetEvaluationResult({
    required this.stats,
    required this.updatedRecords,
    required this.netHpDelta,
    required this.enteredRecoveryMode,
    required this.wouldDropToZeroWithShieldAvailable,
    required this.dailySummary,
    required this.weeklySummary,
    required this.monthlySummary,
  });

  final UserGameStats stats;
  final Map<String, BudgetPeriodRecord> updatedRecords;

  /// Negative means HP decreased; positive means HP restored via typo edit/delete.
  final int netHpDelta;
  final bool enteredRecoveryMode;
  final bool wouldDropToZeroWithShieldAvailable;
  final BudgetSummary dailySummary;
  final BudgetSummary weeklySummary;
  final BudgetSummary monthlySummary;
}

class RewardGrantResult {
  const RewardGrantResult({
    required this.stats,
    required this.leveledUp,
    required this.exitedRecoveryMode,
  });

  final UserGameStats stats;
  final bool leveledUp;
  final bool exitedRecoveryMode;
}

/// Pure-Dart core gamification engine for Catasa.
///
/// Implements:
/// - Incremental multi-tier overbudget HP damage (Daily / Weekly / Monthly)
/// - Typo/Edit safety HP reconciliation within active periods
/// - Opsi 4 Financial Recovery Mode (Last-Stand Shield, 30 HP reset, 0.5x multiplier,
///   1-tap Refleksi +20 HP, Accelerated Regen exit >= 80 HP, Instant Bailout)
/// - Multi-level-up XP progression & CompanionMood resolution
class GameEngineService {
  const GameEngineService();

  /// Previews incremental HP penalty delta if [candidateTx] were added right now.
  ({
    int projectedHpDelta,
    bool triggersLastStandShield,
    BudgetSummary projectedDaily,
  }) previewTransactionImpact({
    required TransactionModel candidateTx,
    required List<TransactionModel> existingTransactions,
    required BudgetConfig budgetConfig,
    required Map<String, BudgetPeriodRecord> existingRecords,
    required UserGameStats currentStats,
    required DateTime now,
    int paydayDay = 1,
    int weekStartDay = DateTime.monday,
  }) {
    final simulatedList = [...existingTransactions, candidateTx];
    final eval = evaluateActivePeriods(
      transactions: simulatedList,
      budgetConfig: budgetConfig,
      existingRecords: existingRecords,
      currentStats: currentStats,
      referenceDate: candidateTx.occurredAt,
      paydayDay: paydayDay,
      weekStartDay: weekStartDay,
    );
    return (
      projectedHpDelta: eval.netHpDelta,
      triggersLastStandShield: eval.wouldDropToZeroWithShieldAvailable,
      projectedDaily: eval.dailySummary,
    );
  }

  /// Evaluates & reconciles active Daily, Weekly, and Monthly periods at [referenceDate].
  ActiveBudgetEvaluationResult evaluateActivePeriods({
    required List<TransactionModel> transactions,
    required BudgetConfig budgetConfig,
    required Map<String, BudgetPeriodRecord> existingRecords,
    required UserGameStats currentStats,
    required DateTime referenceDate,
    int paydayDay = 1,
    int weekStartDay = DateTime.monday,
  }) {
    final records = Map<String, BudgetPeriodRecord>.from(existingRecords);

    final dailySummary = BudgetCalculator.summarizePeriod(
      periodType: BudgetPeriodType.daily,
      transactions: transactions,
      budgetLimit: budgetConfig.dailyLimit,
      referenceDate: referenceDate,
      paydayDay: paydayDay,
      weekStartDay: weekStartDay,
    );
    final weeklySummary = BudgetCalculator.summarizePeriod(
      periodType: BudgetPeriodType.weekly,
      transactions: transactions,
      budgetLimit: budgetConfig.weeklyLimit,
      referenceDate: referenceDate,
      paydayDay: paydayDay,
      weekStartDay: weekStartDay,
    );
    final monthlySummary = BudgetCalculator.summarizePeriod(
      periodType: BudgetPeriodType.monthly,
      transactions: transactions,
      budgetLimit: budgetConfig.monthlyLimit,
      referenceDate: referenceDate,
      paydayDay: paydayDay,
      weekStartDay: weekStartDay,
    );

    var netHpDelta = 0;

    for (final summary in [dailySummary, weeklySummary, monthlySummary]) {
      final key = '${summary.periodType.id}:${summary.periodKey}';
      final prev = records[key];

      // Never mutate already settled past records during active evaluation.
      if (prev != null && prev.status != PeriodRecordStatus.active) {
        continue;
      }

      final effectiveLimit = prev?.budgetLimit ?? summary.limit;
      final targetPenalty = BudgetCalculator.targetOverbudgetPenalty(
        periodType: summary.periodType,
        budgetLimit: effectiveLimit,
        totalSpent: summary.spent,
      );
      final alreadyApplied = prev?.hpPenaltyApplied ?? 0;

      // Incremental damage (negative) OR typo-safety restoration (positive).
      final delta = alreadyApplied - targetPenalty;
      netHpDelta += delta;

      records[key] = (prev ??
              BudgetPeriodRecord(
                periodType: summary.periodType,
                periodKey: summary.periodKey,
                budgetLimit: effectiveLimit,
              ))
          .copyWith(
        totalSpent: summary.spent,
        hpPenaltyApplied: targetPenalty,
      );
    }

    final rawNextHp = currentStats.hp + netHpDelta;
    final wouldDropToZero = rawNextHp <= 0 && netHpDelta < 0;
    final shieldAvailable =
        wouldDropToZero && currentStats.budgetShieldCount > 0;

    var nextStats = currentStats;
    var enteredRecoveryMode = false;

    if (wouldDropToZero) {
      // Opsi 4: Financial Recovery Mode
      // - Streak stops (recorded cleanly), HP resets to 30/100, multiplier 0.5x
      // - Transactions, balances, points, and Level remain 100% untouched!
      enteredRecoveryMode = true;
      nextStats = currentStats.copyWith(
        hp: GameConstants.recoveryResetHp,
        isRecoveryMode: true,
        recoveryReflectionClaimed: false,
        currentHealthyStreak: 0,
      );
    } else {
      final clampedHp = rawNextHp.clamp(1, currentStats.maxHp);
      final exitsRecovery = currentStats.isRecoveryMode &&
          clampedHp >= GameConstants.recoveryExitHpThreshold;
      nextStats = currentStats.copyWith(
        hp: clampedHp,
        isRecoveryMode: exitsRecovery ? false : currentStats.isRecoveryMode,
        recoveryReflectionClaimed: exitsRecovery
            ? false
            : currentStats.recoveryReflectionClaimed,
      );
    }

    return ActiveBudgetEvaluationResult(
      stats: nextStats,
      updatedRecords: records,
      netHpDelta: netHpDelta,
      enteredRecoveryMode: enteredRecoveryMode,
      wouldDropToZeroWithShieldAvailable: shieldAvailable,
      dailySummary: dailySummary,
      weeklySummary: weeklySummary,
      monthlySummary: monthlySummary,
    );
  }

  /// Grants points, XP (with multi-level-up), and optional HP heal.
  RewardGrantResult grantReward({
    required UserGameStats stats,
    int points = 0,
    int xp = 0,
    int hpHeal = 0,
  }) {
    final prevLevel = stats.level;
    var nextLevel = stats.level;
    var nextXp = stats.xp + xp;
    var nextXpReq = stats.xpToNextLevel;

    while (nextXp >= nextXpReq) {
      nextXp -= nextXpReq;
      nextLevel += 1;
      nextXpReq = GameConstants.xpForNextLevel(nextLevel);
    }

    final nextHp = (stats.hp + hpHeal).clamp(0, stats.maxHp);
    final exitedRecovery = stats.isRecoveryMode &&
        nextHp >= GameConstants.recoveryExitHpThreshold;

    final updated = stats.copyWith(
      hp: nextHp,
      isRecoveryMode: exitedRecovery ? false : stats.isRecoveryMode,
      recoveryReflectionClaimed:
          exitedRecovery ? false : stats.recoveryReflectionClaimed,
      level: nextLevel,
      xp: nextXp,
      xpToNextLevel: nextXpReq,
      points: stats.points + points,
    );

    return RewardGrantResult(
      stats: updated,
      leveledUp: nextLevel > prevLevel,
      exitedRecoveryMode: exitedRecovery,
    );
  }

  /// Path 1 of Opsi 4: Free 1-tap Overbudget Reflection (+20 HP once per Recovery cycle).
  UserGameStats applyRecoveryReflection(UserGameStats stats) {
    if (!stats.isRecoveryMode || stats.recoveryReflectionClaimed) {
      return stats;
    }
    final nextHp =
        (stats.hp + GameConstants.recoveryReflectionHeal).clamp(0, stats.maxHp);
    final exited = nextHp >= GameConstants.recoveryExitHpThreshold;
    return stats.copyWith(
      hp: nextHp,
      isRecoveryMode: !exited,
      recoveryReflectionClaimed: exited ? false : true,
    );
  }

  /// Path 2 of Opsi 4: Instant Bailout using 1x Health Elixir or 50 Catasa Points.
  ///
  /// Returns `null` if user has insufficient resources.
  UserGameStats? applyInstantBailout(
    UserGameStats stats, {
    required bool useElixir,
  }) {
    if (useElixir) {
      if (stats.healthElixirCount <= 0) return null;
      return stats.copyWith(
        hp: stats.maxHp,
        isRecoveryMode: false,
        recoveryReflectionClaimed: false,
        healthElixirCount: stats.healthElixirCount - 1,
      );
    }
    if (stats.points < GameConstants.instantBailoutCostPoints) return null;
    return stats.copyWith(
      hp: stats.maxHp,
      isRecoveryMode: false,
      recoveryReflectionClaimed: false,
      points: stats.points - GameConstants.instantBailoutCostPoints,
    );
  }

  /// Checks whether the user repeatedly tagged "Budget Terlalu Ketat" in the last 30 days.
  bool shouldSuggestBudgetCalibration(
    List<OverbudgetReflection> reflections,
    DateTime now,
  ) {
    final cutoff = now.subtract(const Duration(days: 30));
    final count = reflections
        .where(
          (r) =>
              r.triggerTag == OverbudgetTriggerTag.budgetTerlaluKetat &&
              !r.createdAt.isBefore(cutoff),
        )
        .length;
    return count >= GameConstants.tightBudgetCalibrationThreshold;
  }

  /// Resolves the Cozy Companion mood purely from current financial & game state.
  CompanionMood resolveCompanionMood({
    required UserGameStats stats,
    required BudgetSummary dailySummary,
    bool recentSurplusCelebration = false,
    bool recentShieldUsed = false,
  }) {
    if (stats.isRecoveryMode) return CompanionMood.recovery;
    if (recentShieldUsed) return CompanionMood.shielded;
    if (recentSurplusCelebration) return CompanionMood.surplus;
    if (dailySummary.status == BudgetHealthStatus.overbudget ||
        dailySummary.status == BudgetHealthStatus.warning ||
        stats.hp < 70) {
      return CompanionMood.waspada;
    }
    return CompanionMood.prima;
  }
}
