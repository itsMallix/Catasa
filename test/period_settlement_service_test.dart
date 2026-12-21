import 'package:flutter_catasa/core/utils/date_cycle_helper.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:flutter_catasa/features/gamification/domain/period_settlement_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const settlement = PeriodSettlementService();
  const config = BudgetConfig(
    dailyLimit: 100000,
    weeklyLimit: 700000,
    monthlyLimit: 3000000,
  );

  group('PeriodSettlementService', () {
    test('settles surplus day with capped bonus & is 100% idempotent', () {
      final createdAt = DateTime(2026, 12, 20, 8, 0);
      final now = DateTime(2026, 12, 21, 9, 0);
      final yesterdayTx = TransactionModel(
        id: 'tx1',
        walletId: 'w_cash',
        categoryId: 'cat_food',
        type: TransactionType.expense,
        amount: 20000, // 80% surplus -> floor(0.8 * 25) = 20 (cap) -> 10+20 = 30 Pts
        occurredAt: DateTime(2026, 12, 20, 12, 0),
        createdAt: DateTime(2026, 12, 20, 12, 0),
      );

      final first = settlement.settlePendingPeriods(
        now: now,
        userCreatedAt: createdAt,
        transactions: [yesterdayTx],
        budgetConfig: config,
        existingRecords: const {},
        currentStats: const UserGameStats(hp: 90, points: 0),
      );

      expect(first.settledDailyCount, 1);
      expect(first.totalPointsEarned, 30);
      expect(first.stats.points, 30);
      expect(first.stats.hp, 95); // +5 normal regen
      expect(first.stats.currentHealthyStreak, 1);

      // Idempotency check: running again on same day grants ZERO extra rewards!
      final second = settlement.settlePendingPeriods(
        now: now,
        userCreatedAt: createdAt,
        transactions: [yesterdayTx],
        budgetConfig: config,
        existingRecords: first.records,
        currentStats: first.stats,
      );
      expect(second.settledDailyCount, 0);
      expect(second.totalPointsEarned, 0);
      expect(second.stats.points, 30);
      expect(second.stats.hp, 95);
    });

    test('Anti-Ghost-Day gives 0 points without tx or No-Spend confirmation', () {
      final createdAt = DateTime(2026, 12, 20, 8, 0);
      final now = DateTime(2026, 12, 21, 9, 0);

      final ghostRes = settlement.settlePendingPeriods(
        now: now,
        userCreatedAt: createdAt,
        transactions: const [],
        budgetConfig: config,
        existingRecords: const {},
        currentStats: const UserGameStats(currentHealthyStreak: 5),
      );
      expect(ghostRes.totalPointsEarned, 0);
      expect(ghostRes.stats.currentHealthyStreak, 0);
      expect(
        ghostRes.records['daily:2026-12-20']?.status,
        PeriodRecordStatus.settledGhost,
      );

      // Now with No-Spend Day confirmed -> grants full surplus points!
      final confirmedRecords = {
        'daily:2026-12-20': const BudgetPeriodRecord(
          periodType: BudgetPeriodType.daily,
          periodKey: '2026-12-20',
          budgetLimit: 100000,
          noSpendConfirmed: true,
        ),
      };
      final noSpendRes = settlement.settlePendingPeriods(
        now: now,
        userCreatedAt: createdAt,
        transactions: const [],
        budgetConfig: config,
        existingRecords: confirmedRecords,
        currentStats: const UserGameStats(hp: 50, isRecoveryMode: true),
      );
      // In Recovery Mode: 0.5x multiplier on 30 pts = 15 pts, +35 HP regen -> 85 HP (exits recovery!)
      expect(noSpendRes.totalPointsEarned, 15);
      expect(noSpendRes.stats.hp, 85);
      expect(noSpendRes.stats.isRecoveryMode, isFalse);
    });

    test('Budget Lock Rule forfeits surplus bonus when budget was increased mid-day', () {
      final createdAt = DateTime(2026, 12, 20, 8, 0);
      final now = DateTime(2026, 12, 21, 9, 0);
      final tx = TransactionModel(
        id: 'tx1',
        walletId: 'w_cash',
        categoryId: 'cat_food',
        type: TransactionType.expense,
        amount: 50000,
        occurredAt: DateTime(2026, 12, 20, 12, 0),
        createdAt: DateTime(2026, 12, 20, 12, 0),
      );
      final modifiedRecords = {
        'daily:2026-12-20': const BudgetPeriodRecord(
          periodType: BudgetPeriodType.daily,
          periodKey: '2026-12-20',
          budgetLimit: 500000,
          budgetModified: true,
        ),
      };

      final res = settlement.settlePendingPeriods(
        now: now,
        userCreatedAt: createdAt,
        transactions: [tx],
        budgetConfig: config,
        existingRecords: modifiedRecords,
        currentStats: const UserGameStats(),
      );
      // Base 10 pts only (surplus bonus forfeited due to budgetModified)
      expect(res.totalPointsEarned, 10);
    });

    test('unlocks 3-day Frugal Starter milestone automatically', () {
      final createdAt = DateTime(2026, 12, 18, 8, 0);
      final now = DateTime(2026, 12, 21, 9, 0);
      final txs = [
        for (final day in [18, 19, 20])
          TransactionModel(
            id: 'tx_$day',
            walletId: 'w_cash',
            categoryId: 'cat_food',
            type: TransactionType.expense,
            amount: 50000,
            occurredAt: DateTime(2026, 12, day, 12, 0),
            createdAt: DateTime(2026, 12, day, 12, 0),
          ),
      ];

      final res = settlement.settlePendingPeriods(
        now: now,
        userCreatedAt: createdAt,
        transactions: txs,
        budgetConfig: config,
        existingRecords: const {},
        currentStats: const UserGameStats(),
      );

      expect(res.settledDailyCount, 3);
      expect(res.stats.currentHealthyStreak, 3);
      expect(res.newlyUnlockedMilestones.map((m) => m.id), contains('frugal_starter'));
      expect(
        res.records['daily:${DateCycleHelper.dailyKey(DateTime(2026, 12, 20))}']?.status,
        PeriodRecordStatus.settledSurplus,
      );
    });
  });
}
