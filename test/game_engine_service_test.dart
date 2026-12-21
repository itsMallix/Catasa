import 'package:flutter_catasa/core/constants/game_constants.dart';
import 'package:flutter_catasa/features/companions/domain/companion_models.dart';
import 'package:flutter_catasa/features/gamification/domain/budget_calculator.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:flutter_catasa/features/gamification/domain/game_engine_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = GameEngineService();
  final now = DateTime(2026, 12, 21, 14, 0);
  const config = BudgetConfig(
    dailyLimit: 100000,
    weeklyLimit: 700000,
    monthlyLimit: 3000000,
  );

  TransactionModel makeTx({
    required String id,
    required int amount,
    TransactionType type = TransactionType.expense,
    bool isShielded = false,
  }) {
    return TransactionModel(
      id: id,
      walletId: 'w_cash',
      categoryId: 'cat_food',
      type: type,
      amount: amount,
      occurredAt: now,
      isShielded: isShielded,
      createdAt: now,
    );
  }

  group('BudgetCalculator & GameEngineService', () {
    test('smartAutoSplit computes rounded weekly & daily suggestions', () {
      final split = BudgetCalculator.smartAutoSplit(
        monthlyBudget: 3000000,
        daysInCycle: 30,
      );
      expect(split.daily, 100000);
      expect(split.weekly, 695000);
    });

    test('income, transfer, and shielded expenses do not consume budget', () {
      final txs = [
        makeTx(id: '1', amount: 500000, type: TransactionType.income),
        makeTx(id: '2', amount: 300000, type: TransactionType.transfer),
        makeTx(id: '3', amount: 250000, isShielded: true),
        makeTx(id: '4', amount: 40000),
      ];
      final summary = BudgetCalculator.summarizePeriod(
        periodType: BudgetPeriodType.daily,
        transactions: txs,
        budgetLimit: 100000,
        referenceDate: now,
      );
      expect(summary.spent, 40000);
      expect(summary.remaining, 60000);
      expect(summary.status, BudgetHealthStatus.safe);
    });

    test('applies incremental overbudget HP penalty without double charging', () {
      // First expense: 110k (10% over -> -5 HP)
      final tx1 = makeTx(id: '1', amount: 110000);
      final eval1 = engine.evaluateActivePeriods(
        transactions: [tx1],
        budgetConfig: config,
        existingRecords: const {},
        currentStats: const UserGameStats(hp: 100),
        referenceDate: now,
      );
      expect(eval1.netHpDelta, -5);
      expect(eval1.stats.hp, 95);

      // Second expense: +25k -> total 135k (35% over -> tier -12 HP, incremental delta -7!)
      final tx2 = makeTx(id: '2', amount: 25000);
      final eval2 = engine.evaluateActivePeriods(
        transactions: [tx1, tx2],
        budgetConfig: config,
        existingRecords: eval1.updatedRecords,
        currentStats: eval1.stats,
        referenceDate: now,
      );
      expect(eval2.netHpDelta, -7);
      expect(eval2.stats.hp, 88);
    });

    test('typo-safety restores HP when overbudget transaction is edited/deleted', () {
      // User accidentally types 250k instead of 25k (-30 HP daily tier)
      final typoTx = makeTx(id: '1', amount: 250000);
      final evalBad = engine.evaluateActivePeriods(
        transactions: [typoTx],
        budgetConfig: config,
        existingRecords: const {},
        currentStats: const UserGameStats(hp: 100),
        referenceDate: now,
      );
      expect(evalBad.stats.hp, 70);

      // User fixes typo to 25k -> HP restores +30 back to 100!
      final fixedTx = typoTx.copyWith(amount: 25000);
      final evalFixed = engine.evaluateActivePeriods(
        transactions: [fixedTx],
        budgetConfig: config,
        existingRecords: evalBad.updatedRecords,
        currentStats: evalBad.stats,
        referenceDate: now,
      );
      expect(evalFixed.netHpDelta, 30);
      expect(evalFixed.stats.hp, 100);
    });

    test('Opsi 4: HP dropping to 0 enters Recovery Mode (30 HP, 0.5x) & protects points/level', () {
      final fatalTx = makeTx(id: '1', amount: 250000); // -30 HP
      final startStats = const UserGameStats(
        hp: 20,
        level: 4,
        points: 180,
        currentHealthyStreak: 12,
        budgetShieldCount: 1,
      );

      final eval = engine.evaluateActivePeriods(
        transactions: [fatalTx],
        budgetConfig: config,
        existingRecords: const {},
        currentStats: startStats,
        referenceDate: now,
      );

      expect(eval.enteredRecoveryMode, isTrue);
      expect(eval.wouldDropToZeroWithShieldAvailable, isTrue);
      expect(eval.stats.isRecoveryMode, isTrue);
      expect(eval.stats.hp, GameConstants.recoveryResetHp); // 30 HP
      expect(eval.stats.activeMultiplier, 0.5);
      expect(eval.stats.currentHealthyStreak, 0);
      // Guardrail: level & points untouched!
      expect(eval.stats.level, 4);
      expect(eval.stats.points, 180);
    });

    test('Opsi 4 Path 1: 1-tap Recovery Reflection heals +20 HP once per cycle', () {
      const recoveryStats = UserGameStats(
        hp: 30,
        isRecoveryMode: true,
        recoveryReflectionClaimed: false,
      );
      final afterFirst = engine.applyRecoveryReflection(recoveryStats);
      expect(afterFirst.hp, 50);
      expect(afterFirst.isRecoveryMode, isTrue);
      expect(afterFirst.recoveryReflectionClaimed, isTrue);

      // Second reflection in same cycle does not double-heal
      final afterSecond = engine.applyRecoveryReflection(afterFirst);
      expect(afterSecond.hp, 50);
    });

    test('Opsi 4 Path 2: Instant Bailout via 50 Points or Health Elixir exits Recovery Mode', () {
      const recoveryStats = UserGameStats(
        hp: 30,
        isRecoveryMode: true,
        points: 75,
        healthElixirCount: 1,
      );

      final viaPoints = engine.applyInstantBailout(
        recoveryStats,
        useElixir: false,
      );
      expect(viaPoints, isNotNull);
      expect(viaPoints!.hp, 100);
      expect(viaPoints.isRecoveryMode, isFalse);
      expect(viaPoints.points, 25);

      final viaElixir = engine.applyInstantBailout(
        recoveryStats,
        useElixir: true,
      );
      expect(viaElixir, isNotNull);
      expect(viaElixir!.hp, 100);
      expect(viaElixir.isRecoveryMode, isFalse);
      expect(viaElixir.healthElixirCount, 0);
      expect(viaElixir.points, 75);
    });

    test('multi-level-up XP progression & Recovery exit at >= 80 HP', () {
      const stats = UserGameStats(
        hp: 60,
        isRecoveryMode: true,
        level: 1,
        xp: 0,
        xpToNextLevel: 100,
      );
      // 350 XP: Lv1 (100) -> Lv2 (200) -> Lv3 with 50/300 XP; +25 HP -> 85 HP exits recovery!
      final result = engine.grantReward(
        stats: stats,
        points: 40,
        xp: 350,
        hpHeal: 25,
      );
      expect(result.leveledUp, isTrue);
      expect(result.exitedRecoveryMode, isTrue);
      expect(result.stats.level, 3);
      expect(result.stats.xp, 50);
      expect(result.stats.xpToNextLevel, 300);
      expect(result.stats.hp, 85);
      expect(result.stats.isRecoveryMode, isFalse);
    });

    test('shouldSuggestBudgetCalibration triggers when tight-budget tag >= 2 in 30d', () {
      final reflections = [
        OverbudgetReflection(
          id: 'r1',
          triggerTag: OverbudgetTriggerTag.budgetTerlaluKetat,
          periodType: BudgetPeriodType.daily,
          periodKey: '2026-12-10',
          createdAt: now.subtract(const Duration(days: 10)),
        ),
        OverbudgetReflection(
          id: 'r2',
          triggerTag: OverbudgetTriggerTag.budgetTerlaluKetat,
          periodType: BudgetPeriodType.daily,
          periodKey: '2026-12-18',
          createdAt: now.subtract(const Duration(days: 3)),
        ),
      ];
      expect(engine.shouldSuggestBudgetCalibration(reflections, now), isTrue);
    });

    test('resolveCompanionMood respects recovery, shield, surplus, warning, prima priority', () {
      final safeSummary = BudgetCalculator.fromTotals(
        periodType: BudgetPeriodType.daily,
        periodKey: '2026-12-21',
        limit: 100000,
        spent: 20000,
      );
      expect(
        engine.resolveCompanionMood(
          stats: const UserGameStats(hp: 30, isRecoveryMode: true),
          dailySummary: safeSummary,
        ),
        CompanionMood.recovery,
      );
      expect(
        engine.resolveCompanionMood(
          stats: const UserGameStats(hp: 100),
          dailySummary: safeSummary,
          recentShieldUsed: true,
        ),
        CompanionMood.shielded,
      );
      expect(
        engine.resolveCompanionMood(
          stats: const UserGameStats(hp: 100),
          dailySummary: safeSummary,
          recentSurplusCelebration: true,
        ),
        CompanionMood.surplus,
      );
    });
  });
}
