import 'dart:convert';

import 'package:flutter_catasa/core/constants/default_seeds.dart';
import 'package:flutter_catasa/core/constants/game_constants.dart';
import 'package:flutter_catasa/core/storage/catasa_storage.dart';
import 'package:flutter_catasa/core/utils/date_cycle_helper.dart';
import 'package:flutter_catasa/features/companions/domain/companion_models.dart';
import 'package:flutter_catasa/features/gamification/domain/budget_calculator.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:flutter_catasa/features/gamification/domain/game_engine_service.dart';
import 'package:flutter_catasa/features/gamification/domain/period_settlement_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class ActionFeedback {
  const ActionFeedback({
    required this.message,
    this.isWarning = false,
    this.isDanger = false,
    this.enteredRecoveryMode = false,
  });

  final String message;
  final bool isWarning;
  final bool isDanger;
  final bool enteredRecoveryMode;
}

/// Primary offline-first state controller coordinating finance records,
/// 3-layer budgets, Opsi 4 Recovery Mode, Period Settlement, Missions & Vault.
class CatasaController extends ChangeNotifier {
  CatasaController({
    CatasaStorage? storage,
    GameEngineService? gameEngine,
    PeriodSettlementService? settlementService,
    DateTime Function()? clock,
  })  : _storage = storage ?? DefaultCatasaStorage(),
        _gameEngine = gameEngine ?? const GameEngineService(),
        _settlementService = settlementService ?? const PeriodSettlementService(),
        _clock = clock ?? DateTime.now;

  final CatasaStorage _storage;
  final GameEngineService _gameEngine;
  final PeriodSettlementService _settlementService;
  final DateTime Function() _clock;
  final Uuid _uuid = const Uuid();

  bool _isInitialized = false;
  UserProfile _profile = UserProfile(
    id: 'local_user',
    displayName: 'Teman Catasa',
    createdAt: DateTime.now(),
  );
  UserGameStats _stats = const UserGameStats();
  BudgetConfig _budgetConfig = const BudgetConfig(
    dailyLimit: 100000,
    weeklyLimit: 700000,
    monthlyLimit: 3000000,
  );
  List<WalletModel> _wallets = DefaultSeeds.starterWallets();
  List<CategoryModel> _categories = List<CategoryModel>.from(
    DefaultSeeds.defaultCategories,
  );
  List<TransactionModel> _transactions = [];
  Map<String, BudgetPeriodRecord> _periodRecords = {};
  List<OverbudgetReflection> _reflections = [];
  List<ChallengeItem> _challenges = List<ChallengeItem>.from(
    DefaultSeeds.defaultChallenges,
  );

  SettlementBatchResult? _pendingSettlementBanner;
  bool _recentSurplusCelebration = false;
  bool _recentShieldUsed = false;

  // Getters
  bool get isInitialized => _isInitialized;
  DateTime get now => _clock();
  UserProfile get profile => _profile;
  UserGameStats get stats => _stats;
  BudgetConfig get budgetConfig => _budgetConfig;
  List<WalletModel> get wallets =>
      List.unmodifiable(_wallets.where((w) => !w.isArchived));
  List<CategoryModel> get categories =>
      List.unmodifiable(_categories.where((c) => !c.isArchived));
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  Map<String, BudgetPeriodRecord> get periodRecords =>
      Map.unmodifiable(_periodRecords);
  List<OverbudgetReflection> get reflections => List.unmodifiable(_reflections);
  List<ChallengeItem> get challenges => List.unmodifiable(_challenges);
  SettlementBatchResult? get pendingSettlementBanner =>
      _pendingSettlementBanner;

  int get totalBalance =>
      wallets.fold<int>(0, (sum, w) => sum + w.balance);

  BudgetSummary get dailySummary => BudgetCalculator.summarizePeriod(
        periodType: BudgetPeriodType.daily,
        transactions: _transactions,
        budgetLimit: _budgetConfig.dailyLimit,
        referenceDate: now,
        paydayDay: _profile.paydayDay,
        weekStartDay: _profile.weekStartDay,
      );

  BudgetSummary get weeklySummary => BudgetCalculator.summarizePeriod(
        periodType: BudgetPeriodType.weekly,
        transactions: _transactions,
        budgetLimit: _budgetConfig.weeklyLimit,
        referenceDate: now,
        paydayDay: _profile.paydayDay,
        weekStartDay: _profile.weekStartDay,
      );

  BudgetSummary get monthlySummary => BudgetCalculator.summarizePeriod(
        periodType: BudgetPeriodType.monthly,
        transactions: _transactions,
        budgetLimit: _budgetConfig.monthlyLimit,
        referenceDate: now,
        paydayDay: _profile.paydayDay,
        weekStartDay: _profile.weekStartDay,
      );

  int get todayExpense {
    final start = DateCycleHelper.startOfDay(now);
    final end = DateCycleHelper.endOfDay(now);
    return _transactions
        .where(
          (t) =>
              t.type == TransactionType.expense &&
              !t.occurredAt.isBefore(start) &&
              !t.occurredAt.isAfter(end),
        )
        .fold<int>(0, (s, t) => s + t.amount);
  }

  int get todayIncome {
    final start = DateCycleHelper.startOfDay(now);
    final end = DateCycleHelper.endOfDay(now);
    return _transactions
        .where(
          (t) =>
              t.type == TransactionType.income &&
              !t.occurredAt.isBefore(start) &&
              !t.occurredAt.isAfter(end),
        )
        .fold<int>(0, (s, t) => s + t.amount);
  }

  bool get hasConfirmedNoSpendToday {
    final dKey = DateCycleHelper.dailyKey(now);
    final rec = _periodRecords['${BudgetPeriodType.daily.id}:$dKey'];
    return rec?.noSpendConfirmed ?? false;
  }

  bool get shouldSuggestBudgetCalibration =>
      _gameEngine.shouldSuggestBudgetCalibration(_reflections, now);

  CompanionMood get companionMood => _gameEngine.resolveCompanionMood(
        stats: _stats,
        dailySummary: dailySummary,
        recentSurplusCelebration: _recentSurplusCelebration,
        recentShieldUsed: _recentShieldUsed,
      );

  String get companionSpeech {
    return CozyCopyResolver.speechFor(
      mood: companionMood,
      companionName: _profile.effectiveCompanionName,
      remainingDaily: dailySummary.remaining,
      dailyBudget: dailySummary.limit,
      isRecoveryMode: _stats.isRecoveryMode,
      hideBalance: _profile.hideBalanceMode,
    );
  }

  CategoryModel categoryById(String id) => _categories.firstWhere(
        (c) => c.id == id,
        orElse: () => DefaultSeeds.defaultCategories.first,
      );

  WalletModel walletById(String id) => _wallets.firstWhere(
        (w) => w.id == id,
        orElse: () => _wallets.first,
      );

  Future<void> initialize() async {
    if (_isInitialized) return;
    final loaded = await _storage.loadSnapshot();
    if (loaded != null) {
      _profile = loaded.profile;
      _stats = loaded.stats;
      _budgetConfig = loaded.budgetConfig;
      _wallets = loaded.wallets.isNotEmpty
          ? loaded.wallets
          : DefaultSeeds.starterWallets();
      _categories = loaded.categories.isNotEmpty
          ? loaded.categories
          : List<CategoryModel>.from(DefaultSeeds.defaultCategories);
      _transactions = loaded.transactions
        ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
      _periodRecords = loaded.periodRecords;
      _reflections = loaded.reflections;
      _challenges = loaded.challenges.isNotEmpty
          ? loaded.challenges
          : List<ChallengeItem>.from(DefaultSeeds.defaultChallenges);

      if (_profile.isOnboarded) {
        _runPendingSettlements();
      }
    }
    _isInitialized = true;
    notifyListeners();
  }

  void _runPendingSettlements() {
    final result = _settlementService.settlePendingPeriods(
      now: now,
      userCreatedAt: _profile.createdAt,
      transactions: _transactions,
      budgetConfig: _budgetConfig,
      existingRecords: _periodRecords,
      currentStats: _stats,
      paydayDay: _profile.paydayDay,
      weekStartDay: _profile.weekStartDay,
    );
    _stats = result.stats;
    _periodRecords = result.records;
    if (result.hasAnyReward) {
      _pendingSettlementBanner = result;
      _recentSurplusCelebration = true;
      _persist();
    }
  }

  void dismissSettlementBanner() {
    _pendingSettlementBanner = null;
    notifyListeners();
  }

  Future<void> completeOnboarding({
    required String displayName,
    required String companionId,
    required List<WalletModel> wallets,
    required BudgetConfig budgetConfig,
    required int paydayDay,
    required List<String> financialGoals,
  }) async {
    final cleanName = displayName.trim().isEmpty
        ? 'Teman Catasa'
        : displayName.trim();

    _profile = UserProfile(
      id: 'local_user',
      displayName: cleanName,
      paydayDay: paydayDay.clamp(1, 31),
      financialGoals: financialGoals,
      activeCompanionId: companionId,
      activeHabitatId: HabitatCatalog.defaultHabitatId,
      isOnboarded: true,
      createdAt: now,
    );
    _wallets = wallets.isNotEmpty ? wallets : DefaultSeeds.starterWallets();
    _budgetConfig = budgetConfig;
    _stats = const UserGameStats();
    _categories = List<CategoryModel>.from(DefaultSeeds.defaultCategories);
    _challenges = List<ChallengeItem>.from(DefaultSeeds.defaultChallenges);
    _transactions = [];
    _periodRecords = {};
    _reflections = [];
    _recentSurplusCelebration = true;

    notifyListeners();
    await _persist();
  }

  /// Previews budget & HP impact before committing an expense (Quick-Add Live Banner).
  ({
    int projectedHpDelta,
    bool triggersLastStandShield,
    BudgetSummary projectedDaily,
  }) previewExpenseImpact({
    required int amount,
    required DateTime occurredAt,
    required bool isShielded,
  }) {
    final candidate = TransactionModel(
      id: 'preview',
      walletId: _wallets.first.id,
      categoryId: 'cat_food',
      type: TransactionType.expense,
      amount: amount,
      occurredAt: occurredAt,
      isShielded: isShielded,
      createdAt: now,
    );
    return _gameEngine.previewTransactionImpact(
      candidateTx: candidate,
      existingTransactions: _transactions,
      budgetConfig: _budgetConfig,
      existingRecords: _periodRecords,
      currentStats: _stats,
      now: now,
      paydayDay: _profile.paydayDay,
      weekStartDay: _profile.weekStartDay,
    );
  }

  Future<ActionFeedback> addTransaction({
    required TransactionType type,
    required int amount,
    required String walletId,
    String? destinationWalletId,
    required String categoryId,
    String note = '',
    DateTime? occurredAt,
    bool useBudgetShield = false,
  }) async {
    final txTime = occurredAt ?? now;
    final canShield = useBudgetShield &&
        type == TransactionType.expense &&
        _stats.budgetShieldCount > 0;

    final tx = TransactionModel(
      id: _uuid.v4(),
      walletId: walletId,
      destinationWalletId:
          type == TransactionType.transfer ? destinationWalletId : null,
      categoryId: categoryId,
      type: type,
      amount: amount,
      note: note.trim(),
      occurredAt: txTime,
      isShielded: canShield,
      createdAt: now,
    );

    _transactions = [tx, ..._transactions]
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    _applyWalletDelta(tx, multiplier: 1);

    if (canShield) {
      _stats = _stats.copyWith(budgetShieldCount: _stats.budgetShieldCount - 1);
      _recentShieldUsed = true;
      _recentSurplusCelebration = false;
    } else {
      _recentShieldUsed = false;
    }

    // Clear today's no-spend flag if an expense is logged today
    if (type == TransactionType.expense &&
        DateCycleHelper.isSameDay(txTime, now)) {
      final dKey = DateCycleHelper.dailyKey(now);
      final compKey = '${BudgetPeriodType.daily.id}:$dKey';
      final rec = _periodRecords[compKey];
      if (rec != null && rec.noSpendConfirmed) {
        _periodRecords[compKey] = rec.copyWith(noSpendConfirmed: false);
      }
    }

    final eval = _gameEngine.evaluateActivePeriods(
      transactions: _transactions,
      budgetConfig: _budgetConfig,
      existingRecords: _periodRecords,
      currentStats: _stats,
      referenceDate: txTime,
      paydayDay: _profile.paydayDay,
      weekStartDay: _profile.weekStartDay,
    );
    _stats = eval.stats;
    _periodRecords = eval.updatedRecords;
    if (eval.netHpDelta < 0) {
      _recentSurplusCelebration = false;
    }

    notifyListeners();
    await _persist();

    if (canShield) {
      return const ActionFeedback(
        message: 'Tercatat aman dengan Budget Shield! Health tetap terjaga.',
      );
    }
    if (eval.enteredRecoveryMode) {
      return const ActionFeedback(
        message:
            'Health menyentuh 0 — masuk Mode Pemulihan (30 HP). Tenang, semua catatanmu aman.',
        isDanger: true,
        enteredRecoveryMode: true,
      );
    }
    if (eval.netHpDelta < 0) {
      return ActionFeedback(
        message:
            'Transaksi dicatat (${eval.netHpDelta} HP karena melewati batas budget). Pelan-pelan ya!',
        isWarning: true,
      );
    }
    return const ActionFeedback(
      message: 'Transaksi tersimpan rapi!',
    );
  }

  /// Edits a transaction and reconciles wallet balance + active period HP (*typo safety*).
  Future<ActionFeedback> updateTransaction(TransactionModel updated) async {
    final idx = _transactions.indexWhere((t) => t.id == updated.id);
    if (idx == -1) {
      return const ActionFeedback(message: 'Transaksi tidak ditemukan.');
    }
    final old = _transactions[idx];

    // Revert old wallet delta & apply new delta
    _applyWalletDelta(old, multiplier: -1);
    _applyWalletDelta(updated, multiplier: 1);

    final nextList = List<TransactionModel>.from(_transactions);
    nextList[idx] = updated;
    nextList.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    _transactions = nextList;

    final eval = _gameEngine.evaluateActivePeriods(
      transactions: _transactions,
      budgetConfig: _budgetConfig,
      existingRecords: _periodRecords,
      currentStats: _stats,
      referenceDate: updated.occurredAt,
      paydayDay: _profile.paydayDay,
      weekStartDay: _profile.weekStartDay,
    );
    _stats = eval.stats;
    _periodRecords = eval.updatedRecords;

    notifyListeners();
    await _persist();

    if (eval.netHpDelta > 0) {
      return ActionFeedback(
        message: 'Perubahan disimpan! Health dipulihkan +${eval.netHpDelta} HP.',
      );
    }
    if (eval.netHpDelta < 0) {
      return ActionFeedback(
        message: 'Perubahan disimpan (${eval.netHpDelta} HP).',
        isWarning: true,
      );
    }
    return const ActionFeedback(message: 'Transaksi diperbarui.');
  }

  /// Deletes a transaction and reconciles wallet balance + active period HP (*typo safety*).
  Future<ActionFeedback> deleteTransaction(String id) async {
    final idx = _transactions.indexWhere((t) => t.id == id);
    if (idx == -1) {
      return const ActionFeedback(message: 'Transaksi tidak ditemukan.');
    }
    final removed = _transactions[idx];
    _applyWalletDelta(removed, multiplier: -1);

    _transactions = _transactions.where((t) => t.id != id).toList();

    final eval = _gameEngine.evaluateActivePeriods(
      transactions: _transactions,
      budgetConfig: _budgetConfig,
      existingRecords: _periodRecords,
      currentStats: _stats,
      referenceDate: removed.occurredAt,
      paydayDay: _profile.paydayDay,
      weekStartDay: _profile.weekStartDay,
    );
    _stats = eval.stats;
    _periodRecords = eval.updatedRecords;

    notifyListeners();
    await _persist();

    if (eval.netHpDelta > 0) {
      return ActionFeedback(
        message: 'Transaksi dihapus & Health dipulihkan +${eval.netHpDelta} HP.',
      );
    }
    return const ActionFeedback(message: 'Transaksi dihapus.');
  }

  void _applyWalletDelta(TransactionModel tx, {required int multiplier}) {
    final nextWallets = List<WalletModel>.from(_wallets);

    void adjust(String walletId, int delta) {
      final i = nextWallets.indexWhere((w) => w.id == walletId);
      if (i != -1) {
        nextWallets[i] =
            nextWallets[i].copyWith(balance: nextWallets[i].balance + delta);
      }
    }

    switch (tx.type) {
      case TransactionType.expense:
        adjust(tx.walletId, -tx.amount * multiplier);
      case TransactionType.income:
        adjust(tx.walletId, tx.amount * multiplier);
      case TransactionType.transfer:
      case TransactionType.savingAllocation:
        adjust(tx.walletId, -tx.amount * multiplier);
        if (tx.destinationWalletId != null) {
          adjust(tx.destinationWalletId!, tx.amount * multiplier);
        }
    }

    _wallets = nextWallets;
  }

  /// 1-tap confirmation that today had zero spending (prevents Ghost Day).
  Future<ActionFeedback> confirmNoSpendToday() async {
    if (todayExpense > 0) {
      return const ActionFeedback(
        message: 'Hari ini sudah ada catatan pengeluaran ya.',
        isWarning: true,
      );
    }
    final dKey = DateCycleHelper.dailyKey(now);
    final compKey = '${BudgetPeriodType.daily.id}:$dKey';
    final existing = _periodRecords[compKey];

    _periodRecords[compKey] = (existing ??
            BudgetPeriodRecord(
              periodType: BudgetPeriodType.daily,
              periodKey: dKey,
              budgetLimit: _budgetConfig.dailyLimit,
            ))
        .copyWith(noSpendConfirmed: true);

    _recentSurplusCelebration = true;
    notifyListeners();
    await _persist();

    return const ActionFeedback(
      message:
          'No-Spend Day dikonfirmasi! Surplus poin akan cair saat ganti hari.',
    );
  }

  /// Path 1 of Opsi 4: Free 1-tap reflection during Recovery Mode (+20 HP).
  Future<ActionFeedback> submitRecoveryReflection({
    required OverbudgetTriggerTag tag,
    String note = '',
  }) async {
    final dKey = DateCycleHelper.dailyKey(now);
    final reflection = OverbudgetReflection(
      id: _uuid.v4(),
      triggerTag: tag,
      note: note.trim(),
      periodType: BudgetPeriodType.daily,
      periodKey: dKey,
      createdAt: now,
    );
    _reflections = [reflection, ..._reflections];

    final prevHp = _stats.hp;
    _stats = _gameEngine.applyRecoveryReflection(_stats);
    final gained = _stats.hp - prevHp;

    notifyListeners();
    await _persist();

    if (gained > 0) {
      return ActionFeedback(
        message: 'Terima kasih sudah refleksi! Health pulih +$gained HP.',
      );
    }
    return const ActionFeedback(
      message: 'Refleksi dicatat untuk insight keuanganmu.',
    );
  }

  /// Path 2 of Opsi 4: Instant Bailout via Health Elixir or 50 Catasa Points.
  Future<ActionFeedback> triggerInstantBailout({required bool useElixir}) async {
    final next = _gameEngine.applyInstantBailout(_stats, useElixir: useElixir);
    if (next == null) {
      return ActionFeedback(
        message: useElixir
            ? 'Kamu belum punya Health Elixir. Tukar dulu di Reward Vault.'
            : 'Poin belum cukup (butuh ${GameConstants.instantBailoutCostPoints} Pts).',
        isWarning: true,
      );
    }
    _stats = next;
    _recentSurplusCelebration = true;
    notifyListeners();
    await _persist();

    return const ActionFeedback(
      message: 'Berhasil keluar dari Mode Pemulihan! Health kembali 100 HP.',
    );
  }

  /// Updates Daily/Weekly/Monthly budgets & Payday while respecting Budget Lock rule.
  Future<ActionFeedback> updateBudgets({
    required int dailyLimit,
    required int weeklyLimit,
    required int monthlyLimit,
    int? paydayDay,
  }) async {
    final old = _budgetConfig;
    _budgetConfig = BudgetConfig(
      dailyLimit: dailyLimit,
      weeklyLimit: weeklyLimit,
      monthlyLimit: monthlyLimit,
    );
    if (paydayDay != null) {
      _profile = _profile.copyWith(paydayDay: paydayDay.clamp(1, 31));
    }

    // Budget Lock Rule: increasing an active period's limit mid-period marks it modified.
    void markIfIncreased(BudgetPeriodType type, int oldLim, int newLim, String key) {
      if (newLim > oldLim) {
        final compKey = '${type.id}:$key';
        final existing = _periodRecords[compKey];
        if (existing == null || existing.status == PeriodRecordStatus.active) {
          _periodRecords[compKey] = (existing ??
                  BudgetPeriodRecord(
                    periodType: type,
                    periodKey: key,
                    budgetLimit: newLim,
                  ))
              .copyWith(budgetLimit: newLim, budgetModified: true);
        }
      }
    }

    markIfIncreased(
      BudgetPeriodType.daily,
      old.dailyLimit,
      dailyLimit,
      DateCycleHelper.dailyKey(now),
    );
    markIfIncreased(
      BudgetPeriodType.weekly,
      old.weeklyLimit,
      weeklyLimit,
      DateCycleHelper.weeklyKey(now, weekStartDay: _profile.weekStartDay),
    );
    markIfIncreased(
      BudgetPeriodType.monthly,
      old.monthlyLimit,
      monthlyLimit,
      DateCycleHelper.monthlyCycle(now, paydayDay: _profile.paydayDay).key,
    );

    notifyListeners();
    await _persist();
    return const ActionFeedback(message: 'Pengaturan budget diperbarui.');
  }

  Future<ActionFeedback> toggleChallengeForToday(String challengeId) async {
    final idx = _challenges.indexWhere((c) => c.id == challengeId);
    if (idx == -1) return const ActionFeedback(message: 'Misi tidak ditemukan.');

    final todayKey = DateCycleHelper.dailyKey(now);
    final item = _challenges[idx];
    if (item.isCompletedOn(todayKey)) {
      return const ActionFeedback(message: 'Misi ini sudah selesai hari ini!');
    }

    final updated = item.copyWith(
      completedDateKeys: [...item.completedDateKeys, todayKey],
    );
    final nextList = List<ChallengeItem>.from(_challenges);
    nextList[idx] = updated;
    _challenges = nextList;

    final grant = _gameEngine.grantReward(
      stats: _stats,
      points: item.rewardPoints,
      xp: item.rewardXp,
    );
    _stats = grant.stats;
    _recentSurplusCelebration = true;

    notifyListeners();
    await _persist();

    final lvText = grant.leveledUp ? ' · Naik ke Lv. ${_stats.level}!' : '';
    return ActionFeedback(
      message:
          'Misi selesai! +${item.rewardPoints} Pts & +${item.rewardXp} XP$lvText',
    );
  }

  Future<void> addCustomChallenge({
    required String title,
    required String description,
    required ChallengeKind kind,
  }) async {
    final item = ChallengeItem(
      id: _uuid.v4(),
      title: title.trim(),
      description: description.trim(),
      kind: kind,
      rewardPoints: kind == ChallengeKind.frugal ? 15 : 10,
      rewardXp: kind == ChallengeKind.frugal ? 20 : 12,
    );
    _challenges = [item, ..._challenges];
    notifyListeners();
    await _persist();
  }

  Future<ActionFeedback> purchaseReward(RewardItem item) async {
    if (!item.isConsumable && _stats.unlockedRewardIds.contains(item.id)) {
      return const ActionFeedback(message: 'Item ini sudah kamu miliki.');
    }
    if (_stats.points < item.pricePoints) {
      return ActionFeedback(
        message: 'Poin belum cukup (butuh ${item.pricePoints} Pts).',
        isWarning: true,
      );
    }

    var nextStats = _stats.copyWith(points: _stats.points - item.pricePoints);

    if (item.category == RewardCategory.utility) {
      if (item.refId == 'budget_shield') {
        nextStats = nextStats.copyWith(
          budgetShieldCount: nextStats.budgetShieldCount + 1,
        );
      } else if (item.refId == 'health_elixir') {
        nextStats = nextStats.copyWith(
          healthElixirCount: nextStats.healthElixirCount + 1,
        );
      }
    } else {
      nextStats = nextStats.copyWith(
        unlockedRewardIds: [...nextStats.unlockedRewardIds, item.id],
      );
    }

    _stats = nextStats;
    _recentSurplusCelebration = true;
    notifyListeners();
    await _persist();

    return ActionFeedback(
      message: 'Berhasil menukar ${item.name}!',
    );
  }

  bool isRewardUnlocked(String rewardId) =>
      _stats.unlockedRewardIds.contains(rewardId);

  Future<void> equipCompanion(String companionId) async {
    if (!isRewardUnlocked('companion:$companionId')) return;
    _profile = _profile.copyWith(
      activeCompanionId: companionId,
      companionNickname: '',
    );
    notifyListeners();
    await _persist();
  }

  Future<void> updateCompanionNickname(String nickname) async {
    final trimmed = nickname.trim();
    _profile = _profile.copyWith(companionNickname: trimmed);
    notifyListeners();
    await _persist();
  }

  Future<void> equipHabitat(String habitatId) async {
    if (!isRewardUnlocked('habitat:$habitatId')) return;
    _profile = _profile.copyWith(activeHabitatId: habitatId);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleHideBalance() async {
    _profile = _profile.copyWith(hideBalanceMode: !_profile.hideBalanceMode);
    notifyListeners();
    await _persist();
  }

  Future<void> updateDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.length < 2) return;
    _profile = _profile.copyWith(displayName: trimmed);
    notifyListeners();
    await _persist();
  }

  Future<void> addWallet({
    required String name,
    required WalletType type,
    required int initialBalance,
  }) async {
    final iconKey = switch (type) {
      WalletType.cash => 'cash',
      WalletType.bank => 'bank',
      WalletType.ewallet => 'ewallet',
      WalletType.savings => 'savings',
    };
    final wallet = WalletModel(
      id: _uuid.v4(),
      name: name.trim(),
      type: type,
      balance: initialBalance,
      iconKey: iconKey,
    );
    _wallets = [..._wallets, wallet];
    notifyListeners();
    await _persist();
  }

  Future<void> updateWalletBalance(String walletId, int newBalance) async {
    final idx = _wallets.indexWhere((w) => w.id == walletId);
    if (idx == -1) return;
    final next = List<WalletModel>.from(_wallets);
    next[idx] = next[idx].copyWith(balance: newBalance);
    _wallets = next;
    notifyListeners();
    await _persist();
  }

  Future<void> addCategory({
    required String name,
    required TransactionType type,
    required String iconKey,
  }) async {
    final cat = CategoryModel(
      id: _uuid.v4(),
      name: name.trim(),
      type: type,
      iconKey: iconKey,
      isDefault: false,
    );
    _categories = [..._categories, cat];
    notifyListeners();
    await _persist();
  }

  /// Generates clean CSV string of all transactions for local export.
  String exportTransactionsCsv() {
    final buf = StringBuffer()
      ..writeln('Tanggal,Tipe,Kategori,Dompet,Nominal,Catatan,Shielded');
    for (final tx in _transactions) {
      final cat = categoryById(tx.categoryId).name.replaceAll(',', ' ');
      final wal = walletById(tx.walletId).name.replaceAll(',', ' ');
      final note = tx.note.replaceAll(',', ' ').replaceAll('\n', ' ');
      buf.writeln(
        '${tx.occurredAt.toIso8601String()},${tx.type.id},$cat,$wal,${tx.amount},$note,${tx.isShielded}',
      );
    }
    return buf.toString();
  }

  String exportJsonBackup() {
    return const JsonEncoder.withIndent('  ').convert(_toSnapshot().toJson());
  }

  Future<void> resetAllData() async {
    await _storage.clearAll();
    _profile = UserProfile(
      id: 'local_user',
      displayName: 'Teman Catasa',
      isOnboarded: false,
      createdAt: now,
    );
    _stats = const UserGameStats();
    _budgetConfig = const BudgetConfig(
      dailyLimit: 100000,
      weeklyLimit: 700000,
      monthlyLimit: 3000000,
    );
    _wallets = DefaultSeeds.starterWallets();
    _categories = List<CategoryModel>.from(DefaultSeeds.defaultCategories);
    _transactions = [];
    _periodRecords = {};
    _reflections = [];
    _challenges = List<ChallengeItem>.from(DefaultSeeds.defaultChallenges);
    _pendingSettlementBanner = null;
    notifyListeners();
  }

  CatasaSnapshot _toSnapshot() => CatasaSnapshot(
        profile: _profile,
        stats: _stats,
        budgetConfig: _budgetConfig,
        wallets: _wallets,
        categories: _categories,
        transactions: _transactions,
        periodRecords: _periodRecords,
        reflections: _reflections,
        challenges: _challenges,
      );

  Future<void> _persist() async {
    await _storage.saveSnapshot(_toSnapshot());
  }
}
