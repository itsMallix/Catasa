/// Core balancing & gamification constants for Catasa.
class GameConstants {
  GameConstants._();

  static const int maxHp = 100;
  static const int recoveryResetHp = 30;
  static const int recoveryExitHpThreshold = 80;
  static const int recoveryReflectionHeal = 20;
  static const int recoveryDailyOnBudgetHeal = 25;
  static const int recoveryNoSpendHeal = 35;
  static const double recoveryPointsMultiplier = 0.5;
  static const int instantBailoutCostPoints = 50;

  // Normal daily/weekly/monthly rewards
  static const int dailyBasePoints = 10;
  static const int dailyMaxSurplusBonus = 20;
  static const int dailyXpReward = 20;
  static const int dailyNormalHpRegen = 5;

  static const int weeklyMinActiveDays = 4;
  static const int weeklyBasePoints = 50;
  static const int weeklyMaxSurplusBonus = 50;
  static const int weeklyXpReward = 100;
  static const int weeklyHpRegen = 15;

  static const int monthlyMinActiveDays = 15;
  static const int monthlyBasePoints = 200;
  static const int monthlyMaxSurplusBonus = 150;
  static const int monthlyXpReward = 350;
  static const int monthlyHpRegen = 30;

  // Warning threshold (80% of budget)
  static const double warningRatioThreshold = 0.80;

  // Overbudget trigger calibration threshold
  static const int tightBudgetCalibrationThreshold = 2;

  /// XP required to advance from [level] to `level + 1`.
  static int xpForNextLevel(int level) => 100 * (level < 1 ? 1 : level);

  /// Streak multiplier applied to daily surplus points when not in Recovery Mode.
  static double streakMultiplier(int healthyStreakDays, {required bool isRecoveryMode}) {
    if (isRecoveryMode) return recoveryPointsMultiplier;
    if (healthyStreakDays >= 90) return 2.0;
    if (healthyStreakDays >= 30) return 1.5;
    if (healthyStreakDays >= 7) return 1.2;
    return 1.0;
  }

  /// Friendly rank title derived from user's current financial level.
  static String levelTitle(int level) {
    if (level >= 20) return 'Financial Sage';
    if (level >= 15) return 'Cozy Vault Keeper';
    if (level >= 10) return 'Surplus Architect';
    if (level >= 5) return 'Budget Keeper';
    if (level >= 3) return 'Mindful Saver';
    return 'Frugal Starter';
  }
}
