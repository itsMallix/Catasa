import 'package:flutter_catasa/core/constants/game_constants.dart';
import 'package:flutter_catasa/core/theme/palette_catalog.dart';
import 'package:flutter_catasa/features/companions/domain/companion_models.dart';

enum TransactionType {
  expense('expense', 'Pengeluaran'),
  income('income', 'Pemasukan'),
  transfer('transfer', 'Transfer'),
  savingAllocation('saving_allocation', 'Tabungan');

  const TransactionType(this.id, this.label);
  final String id;
  final String label;

  static TransactionType fromId(String? id) => TransactionType.values.firstWhere(
        (e) => e.id == id,
        orElse: () => TransactionType.expense,
      );
}

enum BudgetPeriodType {
  daily('daily', 'Harian'),
  weekly('weekly', 'Mingguan'),
  monthly('monthly', 'Bulanan');

  const BudgetPeriodType(this.id, this.label);
  final String id;
  final String label;

  static BudgetPeriodType fromId(String? id) =>
      BudgetPeriodType.values.firstWhere(
        (e) => e.id == id,
        orElse: () => BudgetPeriodType.daily,
      );
}

enum BudgetHealthStatus {
  safe('safe', 'Aman'),
  warning('warning', 'Hampir Batas'),
  overbudget('overbudget', 'Overbudget');

  const BudgetHealthStatus(this.id, this.label);
  final String id;
  final String label;
}

enum PeriodRecordStatus {
  active('active'),
  settledSurplus('settled_surplus'),
  settledOverbudget('settled_overbudget'),
  settledGhost('settled_ghost');

  const PeriodRecordStatus(this.id);
  final String id;

  static PeriodRecordStatus fromId(String? id) =>
      PeriodRecordStatus.values.firstWhere(
        (e) => e.id == id,
        orElse: () => PeriodRecordStatus.active,
      );
}

enum OverbudgetTriggerTag {
  jajanImpulsif('jajan_impulsif', 'Jajan / Impulsif'),
  nongkrongSosial('nongkrong_sosial', 'Nongkrong / Sosial'),
  kebutuhanDarurat('kebutuhan_darurat', 'Kebutuhan Darurat'),
  tagihanTakTerduga('tagihan_tak_terduga', 'Tagihan Tak Terduga'),
  budgetTerlaluKetat('budget_terlalu_ketat', 'Budget Terlalu Ketat');

  const OverbudgetTriggerTag(this.id, this.label);
  final String id;
  final String label;

  static OverbudgetTriggerTag fromId(String? id) =>
      OverbudgetTriggerTag.values.firstWhere(
        (e) => e.id == id,
        orElse: () => OverbudgetTriggerTag.jajanImpulsif,
      );
}

enum WalletType {
  cash('cash', 'Tunai'),
  bank('bank', 'Rekening Bank'),
  ewallet('ewallet', 'E-Wallet'),
  savings('savings', 'Tabungan');

  const WalletType(this.id, this.label);
  final String id;
  final String label;

  static WalletType fromId(String? id) => WalletType.values.firstWhere(
        (e) => e.id == id,
        orElse: () => WalletType.cash,
      );
}

enum ChallengeKind {
  frugal('frugal', 'Tantangan Hemat'),
  routine('routine', 'Rutinitas Finansial');

  const ChallengeKind(this.id, this.label);
  final String id;
  final String label;

  static ChallengeKind fromId(String? id) => ChallengeKind.values.firstWhere(
        (e) => e.id == id,
        orElse: () => ChallengeKind.frugal,
      );
}

enum RewardCategory {
  companion('companion', 'Companion'),
  habitat('habitat', 'Habitat'),
  themePalette('theme_palette', 'Tema'),
  utility('utility', 'Utility');

  const RewardCategory(this.id, this.label);
  final String id;
  final String label;
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    this.currencyCode = 'IDR',
    this.paydayDay = 1,
    this.weekStartDay = DateTime.monday,
    this.financialGoals = const [],
    this.activeCompanionId = CompanionCatalog.defaultCompanionId,
    this.companionNickname = '',
    this.activeHabitatId = HabitatCatalog.defaultHabitatId,
    this.hideBalanceMode = false,
    this.isOnboarded = false,
    required this.createdAt,
  });

  final String id;
  final String displayName;
  final String currencyCode;
  final int paydayDay;
  final int weekStartDay;
  final List<String> financialGoals;
  final String activeCompanionId;
  final String companionNickname;
  final String activeHabitatId;
  final bool hideBalanceMode;
  final bool isOnboarded;
  final DateTime createdAt;

  String get effectiveCompanionName => companionNickname.trim().isNotEmpty
      ? companionNickname.trim()
      : CompanionCatalog.byId(activeCompanionId).name;

  UserProfile copyWith({
    String? displayName,
    String? currencyCode,
    int? paydayDay,
    int? weekStartDay,
    List<String>? financialGoals,
    String? activeCompanionId,
    String? companionNickname,
    String? activeHabitatId,
    bool? hideBalanceMode,
    bool? isOnboarded,
  }) {
    return UserProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      currencyCode: currencyCode ?? this.currencyCode,
      paydayDay: paydayDay ?? this.paydayDay,
      weekStartDay: weekStartDay ?? this.weekStartDay,
      financialGoals: financialGoals ?? this.financialGoals,
      activeCompanionId: activeCompanionId ?? this.activeCompanionId,
      companionNickname: companionNickname ?? this.companionNickname,
      activeHabitatId: activeHabitatId ?? this.activeHabitatId,
      hideBalanceMode: hideBalanceMode ?? this.hideBalanceMode,
      isOnboarded: isOnboarded ?? this.isOnboarded,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'displayName': displayName,
        'currencyCode': currencyCode,
        'paydayDay': paydayDay,
        'weekStartDay': weekStartDay,
        'financialGoals': financialGoals,
        'activeCompanionId': activeCompanionId,
        'companionNickname': companionNickname,
        'activeHabitatId': activeHabitatId,
        'hideBalanceMode': hideBalanceMode,
        'isOnboarded': isOnboarded,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: (json['id'] as String?) ?? 'local_user',
        displayName: (json['displayName'] as String?) ?? 'Teman Catasa',
        currencyCode: (json['currencyCode'] as String?) ?? 'IDR',
        paydayDay: (json['paydayDay'] as int?) ?? 1,
        weekStartDay: (json['weekStartDay'] as int?) ?? DateTime.monday,
        financialGoals: (json['financialGoals'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        activeCompanionId: (json['activeCompanionId'] as String?) ??
            CompanionCatalog.defaultCompanionId,
        companionNickname: (json['companionNickname'] as String?) ?? '',
        activeHabitatId: (json['activeHabitatId'] as String?) ??
            HabitatCatalog.defaultHabitatId,
        hideBalanceMode: (json['hideBalanceMode'] as bool?) ?? false,
        isOnboarded: (json['isOnboarded'] as bool?) ?? false,
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class UserGameStats {
  const UserGameStats({
    this.hp = GameConstants.maxHp,
    this.maxHp = GameConstants.maxHp,
    this.isRecoveryMode = false,
    this.recoveryReflectionClaimed = false,
    this.level = 1,
    this.xp = 0,
    this.xpToNextLevel = 100,
    this.points = 0,
    this.currentHealthyStreak = 0,
    this.longestHealthyStreak = 0,
    this.totalSurplusDays = 0,
    this.totalOverbudgetDays = 0,
    this.budgetShieldCount = 1, // Starter 1x shield for cozy onboarding safety
    this.healthElixirCount = 0,
    this.unlockedMilestoneIds = const [],
    this.unlockedRewardIds = const [
      'companion:mochi',
      'companion:kobo',
      'companion:poko',
      'habitat:kamar_hangat',
      'palette:pixel_sage',
      'palette:lineage_teal',
      'palette:pixel_ocean',
      'palette:terracotta',
      'palette:lavender_dusk',
      'palette:monochrome_ink',
    ],
  });

  final int hp;
  final int maxHp;
  final bool isRecoveryMode;
  final bool recoveryReflectionClaimed;
  final int level;
  final int xp;
  final int xpToNextLevel;
  final int points;
  final int currentHealthyStreak;
  final int longestHealthyStreak;
  final int totalSurplusDays;
  final int totalOverbudgetDays;
  final int budgetShieldCount;
  final int healthElixirCount;
  final List<String> unlockedMilestoneIds;
  final List<String> unlockedRewardIds;

  double get activeMultiplier => GameConstants.streakMultiplier(
        currentHealthyStreak,
        isRecoveryMode: isRecoveryMode,
      );

  UserGameStats copyWith({
    int? hp,
    int? maxHp,
    bool? isRecoveryMode,
    bool? recoveryReflectionClaimed,
    int? level,
    int? xp,
    int? xpToNextLevel,
    int? points,
    int? currentHealthyStreak,
    int? longestHealthyStreak,
    int? totalSurplusDays,
    int? totalOverbudgetDays,
    int? budgetShieldCount,
    int? healthElixirCount,
    List<String>? unlockedMilestoneIds,
    List<String>? unlockedRewardIds,
  }) {
    return UserGameStats(
      hp: hp ?? this.hp,
      maxHp: maxHp ?? this.maxHp,
      isRecoveryMode: isRecoveryMode ?? this.isRecoveryMode,
      recoveryReflectionClaimed:
          recoveryReflectionClaimed ?? this.recoveryReflectionClaimed,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      xpToNextLevel: xpToNextLevel ?? this.xpToNextLevel,
      points: points ?? this.points,
      currentHealthyStreak: currentHealthyStreak ?? this.currentHealthyStreak,
      longestHealthyStreak: longestHealthyStreak ?? this.longestHealthyStreak,
      totalSurplusDays: totalSurplusDays ?? this.totalSurplusDays,
      totalOverbudgetDays: totalOverbudgetDays ?? this.totalOverbudgetDays,
      budgetShieldCount: budgetShieldCount ?? this.budgetShieldCount,
      healthElixirCount: healthElixirCount ?? this.healthElixirCount,
      unlockedMilestoneIds: unlockedMilestoneIds ?? this.unlockedMilestoneIds,
      unlockedRewardIds: unlockedRewardIds ?? this.unlockedRewardIds,
    );
  }

  Map<String, dynamic> toJson() => {
        'hp': hp,
        'maxHp': maxHp,
        'isRecoveryMode': isRecoveryMode,
        'recoveryReflectionClaimed': recoveryReflectionClaimed,
        'level': level,
        'xp': xp,
        'xpToNextLevel': xpToNextLevel,
        'points': points,
        'currentHealthyStreak': currentHealthyStreak,
        'longestHealthyStreak': longestHealthyStreak,
        'totalSurplusDays': totalSurplusDays,
        'totalOverbudgetDays': totalOverbudgetDays,
        'budgetShieldCount': budgetShieldCount,
        'healthElixirCount': healthElixirCount,
        'unlockedMilestoneIds': unlockedMilestoneIds,
        'unlockedRewardIds': unlockedRewardIds,
      };

  factory UserGameStats.fromJson(Map<String, dynamic> json) {
    final defaults = const UserGameStats();
    return UserGameStats(
      hp: (json['hp'] as int?) ?? defaults.hp,
      maxHp: (json['maxHp'] as int?) ?? defaults.maxHp,
      isRecoveryMode: (json['isRecoveryMode'] as bool?) ?? false,
      recoveryReflectionClaimed:
          (json['recoveryReflectionClaimed'] as bool?) ?? false,
      level: (json['level'] as int?) ?? 1,
      xp: (json['xp'] as int?) ?? 0,
      xpToNextLevel: (json['xpToNextLevel'] as int?) ?? 100,
      points: (json['points'] as int?) ?? 0,
      currentHealthyStreak: (json['currentHealthyStreak'] as int?) ?? 0,
      longestHealthyStreak: (json['longestHealthyStreak'] as int?) ?? 0,
      totalSurplusDays: (json['totalSurplusDays'] as int?) ?? 0,
      totalOverbudgetDays: (json['totalOverbudgetDays'] as int?) ?? 0,
      budgetShieldCount: (json['budgetShieldCount'] as int?) ?? 1,
      healthElixirCount: (json['healthElixirCount'] as int?) ?? 0,
      unlockedMilestoneIds: (json['unlockedMilestoneIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      unlockedRewardIds: (json['unlockedRewardIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          defaults.unlockedRewardIds,
    );
  }
}

class WalletModel {
  const WalletModel({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    this.iconKey = 'wallet',
    this.isArchived = false,
  });

  final String id;
  final String name;
  final WalletType type;
  final int balance;
  final String iconKey;
  final bool isArchived;

  WalletModel copyWith({
    String? name,
    WalletType? type,
    int? balance,
    String? iconKey,
    bool? isArchived,
  }) {
    return WalletModel(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      iconKey: iconKey ?? this.iconKey,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.id,
        'balance': balance,
        'iconKey': iconKey,
        'isArchived': isArchived,
      };

  factory WalletModel.fromJson(Map<String, dynamic> json) => WalletModel(
        id: json['id'] as String,
        name: json['name'] as String,
        type: WalletType.fromId(json['type'] as String?),
        balance: (json['balance'] as int?) ?? 0,
        iconKey: (json['iconKey'] as String?) ?? 'wallet',
        isArchived: (json['isArchived'] as bool?) ?? false,
      );
}

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    this.isDefault = true,
    this.isArchived = false,
  });

  final String id;
  final String name;
  final TransactionType type;
  final String iconKey;
  final bool isDefault;
  final bool isArchived;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.id,
        'iconKey': iconKey,
        'isDefault': isDefault,
        'isArchived': isArchived,
      };

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as String,
        name: json['name'] as String,
        type: TransactionType.fromId(json['type'] as String?),
        iconKey: (json['iconKey'] as String?) ?? 'category',
        isDefault: (json['isDefault'] as bool?) ?? true,
        isArchived: (json['isArchived'] as bool?) ?? false,
      );
}

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.walletId,
    this.destinationWalletId,
    required this.categoryId,
    required this.type,
    required this.amount,
    this.note = '',
    required this.occurredAt,
    this.isShielded = false,
    required this.createdAt,
  });

  final String id;
  final String walletId;
  final String? destinationWalletId;
  final String categoryId;
  final TransactionType type;
  final int amount;
  final String note;
  final DateTime occurredAt;
  final bool isShielded;
  final DateTime createdAt;

  TransactionModel copyWith({
    String? walletId,
    String? destinationWalletId,
    String? categoryId,
    TransactionType? type,
    int? amount,
    String? note,
    DateTime? occurredAt,
    bool? isShielded,
  }) {
    return TransactionModel(
      id: id,
      walletId: walletId ?? this.walletId,
      destinationWalletId: destinationWalletId ?? this.destinationWalletId,
      categoryId: categoryId ?? this.categoryId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      isShielded: isShielded ?? this.isShielded,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'walletId': walletId,
        'destinationWalletId': destinationWalletId,
        'categoryId': categoryId,
        'type': type.id,
        'amount': amount,
        'note': note,
        'occurredAt': occurredAt.toIso8601String(),
        'isShielded': isShielded,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        id: json['id'] as String,
        walletId: json['walletId'] as String,
        destinationWalletId: json['destinationWalletId'] as String?,
        categoryId: json['categoryId'] as String,
        type: TransactionType.fromId(json['type'] as String?),
        amount: (json['amount'] as int?) ?? 0,
        note: (json['note'] as String?) ?? '',
        occurredAt: DateTime.parse(json['occurredAt'] as String),
        isShielded: (json['isShielded'] as bool?) ?? false,
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class BudgetConfig {
  const BudgetConfig({
    required this.dailyLimit,
    required this.weeklyLimit,
    required this.monthlyLimit,
  });

  final int dailyLimit;
  final int weeklyLimit;
  final int monthlyLimit;

  int limitFor(BudgetPeriodType type) {
    switch (type) {
      case BudgetPeriodType.daily:
        return dailyLimit;
      case BudgetPeriodType.weekly:
        return weeklyLimit;
      case BudgetPeriodType.monthly:
        return monthlyLimit;
    }
  }

  BudgetConfig copyWith({
    int? dailyLimit,
    int? weeklyLimit,
    int? monthlyLimit,
  }) {
    return BudgetConfig(
      dailyLimit: dailyLimit ?? this.dailyLimit,
      weeklyLimit: weeklyLimit ?? this.weeklyLimit,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
    );
  }

  Map<String, dynamic> toJson() => {
        'dailyLimit': dailyLimit,
        'weeklyLimit': weeklyLimit,
        'monthlyLimit': monthlyLimit,
      };

  factory BudgetConfig.fromJson(Map<String, dynamic> json) => BudgetConfig(
        dailyLimit: (json['dailyLimit'] as int?) ?? 100000,
        weeklyLimit: (json['weeklyLimit'] as int?) ?? 700000,
        monthlyLimit: (json['monthlyLimit'] as int?) ?? 3000000,
      );
}

class BudgetPeriodRecord {
  const BudgetPeriodRecord({
    required this.periodType,
    required this.periodKey,
    required this.budgetLimit,
    this.totalSpent = 0,
    this.hpPenaltyApplied = 0,
    this.pointsAwarded = 0,
    this.xpAwarded = 0,
    this.noSpendConfirmed = false,
    this.budgetModified = false,
    this.status = PeriodRecordStatus.active,
    this.settledAt,
  });

  final BudgetPeriodType periodType;
  final String periodKey;
  final int budgetLimit;
  final int totalSpent;
  final int hpPenaltyApplied;
  final int pointsAwarded;
  final int xpAwarded;
  final bool noSpendConfirmed;
  final bool budgetModified;
  final PeriodRecordStatus status;
  final DateTime? settledAt;

  String get compositeKey => '${periodType.id}:$periodKey';

  BudgetPeriodRecord copyWith({
    int? budgetLimit,
    int? totalSpent,
    int? hpPenaltyApplied,
    int? pointsAwarded,
    int? xpAwarded,
    bool? noSpendConfirmed,
    bool? budgetModified,
    PeriodRecordStatus? status,
    DateTime? settledAt,
  }) {
    return BudgetPeriodRecord(
      periodType: periodType,
      periodKey: periodKey,
      budgetLimit: budgetLimit ?? this.budgetLimit,
      totalSpent: totalSpent ?? this.totalSpent,
      hpPenaltyApplied: hpPenaltyApplied ?? this.hpPenaltyApplied,
      pointsAwarded: pointsAwarded ?? this.pointsAwarded,
      xpAwarded: xpAwarded ?? this.xpAwarded,
      noSpendConfirmed: noSpendConfirmed ?? this.noSpendConfirmed,
      budgetModified: budgetModified ?? this.budgetModified,
      status: status ?? this.status,
      settledAt: settledAt ?? this.settledAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'periodType': periodType.id,
        'periodKey': periodKey,
        'budgetLimit': budgetLimit,
        'totalSpent': totalSpent,
        'hpPenaltyApplied': hpPenaltyApplied,
        'pointsAwarded': pointsAwarded,
        'xpAwarded': xpAwarded,
        'noSpendConfirmed': noSpendConfirmed,
        'budgetModified': budgetModified,
        'status': status.id,
        'settledAt': settledAt?.toIso8601String(),
      };

  factory BudgetPeriodRecord.fromJson(Map<String, dynamic> json) =>
      BudgetPeriodRecord(
        periodType: BudgetPeriodType.fromId(json['periodType'] as String?),
        periodKey: json['periodKey'] as String,
        budgetLimit: (json['budgetLimit'] as int?) ?? 0,
        totalSpent: (json['totalSpent'] as int?) ?? 0,
        hpPenaltyApplied: (json['hpPenaltyApplied'] as int?) ?? 0,
        pointsAwarded: (json['pointsAwarded'] as int?) ?? 0,
        xpAwarded: (json['xpAwarded'] as int?) ?? 0,
        noSpendConfirmed: (json['noSpendConfirmed'] as bool?) ?? false,
        budgetModified: (json['budgetModified'] as bool?) ?? false,
        status: PeriodRecordStatus.fromId(json['status'] as String?),
        settledAt: json['settledAt'] != null
            ? DateTime.tryParse(json['settledAt'] as String)
            : null,
      );
}

class OverbudgetReflection {
  const OverbudgetReflection({
    required this.id,
    required this.triggerTag,
    this.note = '',
    required this.periodType,
    required this.periodKey,
    required this.createdAt,
  });

  final String id;
  final OverbudgetTriggerTag triggerTag;
  final String note;
  final BudgetPeriodType periodType;
  final String periodKey;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'triggerTag': triggerTag.id,
        'note': note,
        'periodType': periodType.id,
        'periodKey': periodKey,
        'createdAt': createdAt.toIso8601String(),
      };

  factory OverbudgetReflection.fromJson(Map<String, dynamic> json) =>
      OverbudgetReflection(
        id: json['id'] as String,
        triggerTag: OverbudgetTriggerTag.fromId(json['triggerTag'] as String?),
        note: (json['note'] as String?) ?? '',
        periodType: BudgetPeriodType.fromId(json['periodType'] as String?),
        periodKey: (json['periodKey'] as String?) ?? '',
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class ChallengeItem {
  const ChallengeItem({
    required this.id,
    required this.title,
    required this.description,
    required this.kind,
    required this.rewardPoints,
    required this.rewardXp,
    this.completedDateKeys = const [],
  });

  final String id;
  final String title;
  final String description;
  final ChallengeKind kind;
  final int rewardPoints;
  final int rewardXp;
  final List<String> completedDateKeys;

  bool isCompletedOn(String dailyKey) => completedDateKeys.contains(dailyKey);

  ChallengeItem copyWith({
    String? title,
    String? description,
    List<String>? completedDateKeys,
  }) {
    return ChallengeItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      kind: kind,
      rewardPoints: rewardPoints,
      rewardXp: rewardXp,
      completedDateKeys: completedDateKeys ?? this.completedDateKeys,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'kind': kind.id,
        'rewardPoints': rewardPoints,
        'rewardXp': rewardXp,
        'completedDateKeys': completedDateKeys,
      };

  factory ChallengeItem.fromJson(Map<String, dynamic> json) => ChallengeItem(
        id: json['id'] as String,
        title: json['title'] as String,
        description: (json['description'] as String?) ?? '',
        kind: ChallengeKind.fromId(json['kind'] as String?),
        rewardPoints: (json['rewardPoints'] as int?) ?? 10,
        rewardXp: (json['rewardXp'] as int?) ?? 15,
        completedDateKeys: (json['completedDateKeys'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
      );
}

class MilestoneDef {
  const MilestoneDef({
    required this.id,
    required this.title,
    required this.requiredDays,
    required this.rewardPoints,
    required this.rewardXp,
  });

  final String id;
  final String title;
  final int requiredDays;
  final int rewardPoints;
  final int rewardXp;
}

class MilestoneCatalog {
  MilestoneCatalog._();

  static const List<MilestoneDef> all = [
    MilestoneDef(
      id: 'frugal_starter',
      title: 'Frugal Starter',
      requiredDays: 3,
      rewardPoints: 25,
      rewardXp: 40,
    ),
    MilestoneDef(
      id: 'budget_keeper',
      title: 'Budget Keeper',
      requiredDays: 7,
      rewardPoints: 60,
      rewardXp: 90,
    ),
    MilestoneDef(
      id: 'surplus_master',
      title: 'Surplus Master',
      requiredDays: 30,
      rewardPoints: 180,
      rewardXp: 250,
    ),
    MilestoneDef(
      id: 'quarter_guardian',
      title: 'Quarter Guardian',
      requiredDays: 90,
      rewardPoints: 400,
      rewardXp: 500,
    ),
    MilestoneDef(
      id: 'iron_wallet',
      title: 'Iron Wallet',
      requiredDays: 180,
      rewardPoints: 700,
      rewardXp: 900,
    ),
    MilestoneDef(
      id: 'financial_sage',
      title: 'Financial Sage',
      requiredDays: 365,
      rewardPoints: 1500,
      rewardXp: 2000,
    ),
  ];
}

class RewardItem {
  const RewardItem({
    required this.id,
    required this.category,
    required this.refId,
    required this.name,
    required this.description,
    required this.pricePoints,
    this.isConsumable = false,
  });

  final String id;
  final RewardCategory category;
  final String refId;
  final String name;
  final String description;
  final int pricePoints;
  final bool isConsumable;
}

class RewardCatalog {
  RewardCatalog._();

  static List<RewardItem> get all {
    return [
      // Utility consumables
      const RewardItem(
        id: 'utility:budget_shield',
        category: RewardCategory.utility,
        refId: 'budget_shield',
        name: 'Budget Shield',
        description:
            'Melindungi Health (HP) dari 1x pengeluaran darurat yang melewati budget.',
        pricePoints: 45,
        isConsumable: true,
      ),
      const RewardItem(
        id: 'utility:health_elixir',
        category: RewardCategory.utility,
        refId: 'health_elixir',
        name: 'Health Elixir',
        description:
            'Memulihkan Health ke 100 HP & keluar instan dari Mode Pemulihan.',
        pricePoints: 50,
        isConsumable: true,
      ),
      // Companions
      ...CompanionCatalog.all.map(
        (c) => RewardItem(
          id: 'companion:${c.id}',
          category: RewardCategory.companion,
          refId: c.id,
          name: c.name,
          description: '${c.species} — ${c.bio}',
          pricePoints: c.pricePoints,
        ),
      ),
      // Habitats
      ...HabitatCatalog.all.map(
        (h) => RewardItem(
          id: 'habitat:${h.id}',
          category: RewardCategory.habitat,
          refId: h.id,
          name: h.name,
          description: h.description,
          pricePoints: h.pricePoints,
        ),
      ),
      // Palettes
      ...PaletteCatalog.all.map(
        (p) => RewardItem(
          id: 'palette:${p.id}',
          category: RewardCategory.themePalette,
          refId: p.id,
          name: p.name,
          description: p.tagline,
          pricePoints: p.pricePoints,
        ),
      ),
    ];
  }
}

/// Complete serializable snapshot of Catasa state (local storage & widget-ready).
class CatasaSnapshot {
  const CatasaSnapshot({
    required this.profile,
    required this.stats,
    required this.budgetConfig,
    required this.wallets,
    required this.categories,
    required this.transactions,
    required this.periodRecords,
    required this.reflections,
    required this.challenges,
  });

  final UserProfile profile;
  final UserGameStats stats;
  final BudgetConfig budgetConfig;
  final List<WalletModel> wallets;
  final List<CategoryModel> categories;
  final List<TransactionModel> transactions;
  final Map<String, BudgetPeriodRecord> periodRecords;
  final List<OverbudgetReflection> reflections;
  final List<ChallengeItem> challenges;

  Map<String, dynamic> toJson() => {
        'version': 1,
        'profile': profile.toJson(),
        'stats': stats.toJson(),
        'budgetConfig': budgetConfig.toJson(),
        'wallets': wallets.map((w) => w.toJson()).toList(),
        'categories': categories.map((c) => c.toJson()).toList(),
        'transactions': transactions.map((t) => t.toJson()).toList(),
        'periodRecords':
            periodRecords.map((key, value) => MapEntry(key, value.toJson())),
        'reflections': reflections.map((r) => r.toJson()).toList(),
        'challenges': challenges.map((c) => c.toJson()).toList(),
      };

  factory CatasaSnapshot.fromJson(Map<String, dynamic> json) {
    final rawRecords =
        (json['periodRecords'] as Map<String, dynamic>?) ?? const {};
    return CatasaSnapshot(
      profile: UserProfile.fromJson(
        (json['profile'] as Map<String, dynamic>?) ?? const {},
      ),
      stats: UserGameStats.fromJson(
        (json['stats'] as Map<String, dynamic>?) ?? const {},
      ),
      budgetConfig: BudgetConfig.fromJson(
        (json['budgetConfig'] as Map<String, dynamic>?) ?? const {},
      ),
      wallets: ((json['wallets'] as List<dynamic>?) ?? const [])
          .map((e) => WalletModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      categories: ((json['categories'] as List<dynamic>?) ?? const [])
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      transactions: ((json['transactions'] as List<dynamic>?) ?? const [])
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      periodRecords: rawRecords.map(
        (k, v) => MapEntry(
          k,
          BudgetPeriodRecord.fromJson(v as Map<String, dynamic>),
        ),
      ),
      reflections: ((json['reflections'] as List<dynamic>?) ?? const [])
          .map((e) => OverbudgetReflection.fromJson(e as Map<String, dynamic>))
          .toList(),
      challenges: ((json['challenges'] as List<dynamic>?) ?? const [])
          .map((e) => ChallengeItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
