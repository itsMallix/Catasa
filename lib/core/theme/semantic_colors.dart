import 'package:material_ui/material_ui.dart';

/// Harmonized semantic finance & gamification colors for Catasa.
///
/// Feature widgets must ALWAYS read colors from `Theme.of(context).colorScheme`
/// or `Theme.of(context).extension<CatasaSemanticColors>()!`.
@immutable
class CatasaSemanticColors extends ThemeExtension<CatasaSemanticColors> {
  const CatasaSemanticColors({
    required this.surplus,
    required this.onSurplus,
    required this.surplusContainer,
    required this.onSurplusContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.danger,
    required this.onDanger,
    required this.dangerContainer,
    required this.onDangerContainer,
    required this.points,
    required this.pointsContainer,
    required this.onPointsContainer,
    required this.health,
    required this.healthContainer,
    required this.onHealthContainer,
    required this.recoveryBanner,
    required this.onRecoveryBanner,
    required this.amoledBorder,
    required this.isAmoled,
  });

  final Color surplus;
  final Color onSurplus;
  final Color surplusContainer;
  final Color onSurplusContainer;

  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  final Color danger;
  final Color onDanger;
  final Color dangerContainer;
  final Color onDangerContainer;

  final Color points;
  final Color pointsContainer;
  final Color onPointsContainer;

  final Color health;
  final Color healthContainer;
  final Color onHealthContainer;

  final Color recoveryBanner;
  final Color onRecoveryBanner;

  final Color amoledBorder;
  final bool isAmoled;

  /// Generates warm, cozy, WCAG-accessible semantic tokens harmonized with [scheme].
  factory CatasaSemanticColors.fromColorScheme(
    ColorScheme scheme, {
    required bool isAmoled,
  }) {
    final isDark = scheme.brightness == Brightness.dark;
    if (isDark) {
      return CatasaSemanticColors(
        surplus: const Color(0xFF7BD89E),
        onSurplus: const Color(0xFF00391D),
        surplusContainer: isAmoled
            ? const Color(0xFF102419)
            : const Color(0xFF173A27),
        onSurplusContainer: const Color(0xFFC5F4D5),
        warning: const Color(0xFFF3C36B),
        onWarning: const Color(0xFF3E2900),
        warningContainer: isAmoled
            ? const Color(0xFF281F0C)
            : const Color(0xFF423112),
        onWarningContainer: const Color(0xFFFFE4B5),
        danger: const Color(0xFFF38B8B),
        onDanger: const Color(0xFF4F0E12),
        dangerContainer: isAmoled
            ? const Color(0xFF2A1214)
            : const Color(0xFF4D1F23),
        onDangerContainer: const Color(0xFFFFDAD9),
        points: const Color(0xFFF5C969),
        pointsContainer: isAmoled
            ? const Color(0xFF251E0D)
            : const Color(0xFF3C3014),
        onPointsContainer: const Color(0xFFFFE7B0),
        health: const Color(0xFF7CD4A0),
        healthContainer: isAmoled
            ? const Color(0xFF132219)
            : const Color(0xFF1D3829),
        onHealthContainer: const Color(0xFFC9F2D7),
        recoveryBanner: isAmoled
            ? const Color(0xFF1B1922)
            : const Color(0xFF2D2838),
        onRecoveryBanner: const Color(0xFFE7DEFF),
        amoledBorder: scheme.outlineVariant.withValues(alpha: 0.42),
        isAmoled: isAmoled,
      );
    }

    return CatasaSemanticColors(
      surplus: const Color(0xFF26734B),
      onSurplus: const Color(0xFFFFFFFF),
      surplusContainer: const Color(0xFFD8F3E1),
      onSurplusContainer: const Color(0xFF0D3821),
      warning: const Color(0xFFA66B14),
      onWarning: const Color(0xFFFFFFFF),
      warningContainer: const Color(0xFFFFEBC8),
      onWarningContainer: const Color(0xFF422700),
      danger: const Color(0xFFB83E46),
      onDanger: const Color(0xFFFFFFFF),
      dangerContainer: const Color(0xFFFFDFDF),
      onDangerContainer: const Color(0xFF4D0D14),
      points: const Color(0xFFA87010),
      pointsContainer: const Color(0xFFFFEEC8),
      onPointsContainer: const Color(0xFF3D2500),
      health: const Color(0xFF2B7A52),
      healthContainer: const Color(0xFFD7F2E2),
      onHealthContainer: const Color(0xFF0B3720),
      recoveryBanner: const Color(0xFFEFE8FB),
      onRecoveryBanner: const Color(0xFF352654),
      amoledBorder: scheme.outlineVariant.withValues(alpha: 0.25),
      isAmoled: false,
    );
  }

  @override
  CatasaSemanticColors copyWith({
    Color? surplus,
    Color? onSurplus,
    Color? surplusContainer,
    Color? onSurplusContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? danger,
    Color? onDanger,
    Color? dangerContainer,
    Color? onDangerContainer,
    Color? points,
    Color? pointsContainer,
    Color? onPointsContainer,
    Color? health,
    Color? healthContainer,
    Color? onHealthContainer,
    Color? recoveryBanner,
    Color? onRecoveryBanner,
    Color? amoledBorder,
    bool? isAmoled,
  }) {
    return CatasaSemanticColors(
      surplus: surplus ?? this.surplus,
      onSurplus: onSurplus ?? this.onSurplus,
      surplusContainer: surplusContainer ?? this.surplusContainer,
      onSurplusContainer: onSurplusContainer ?? this.onSurplusContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      onDangerContainer: onDangerContainer ?? this.onDangerContainer,
      points: points ?? this.points,
      pointsContainer: pointsContainer ?? this.pointsContainer,
      onPointsContainer: onPointsContainer ?? this.onPointsContainer,
      health: health ?? this.health,
      healthContainer: healthContainer ?? this.healthContainer,
      onHealthContainer: onHealthContainer ?? this.onHealthContainer,
      recoveryBanner: recoveryBanner ?? this.recoveryBanner,
      onRecoveryBanner: onRecoveryBanner ?? this.onRecoveryBanner,
      amoledBorder: amoledBorder ?? this.amoledBorder,
      isAmoled: isAmoled ?? this.isAmoled,
    );
  }

  @override
  CatasaSemanticColors lerp(
    covariant ThemeExtension<CatasaSemanticColors>? other,
    double t,
  ) {
    if (other is! CatasaSemanticColors) return this;
    return CatasaSemanticColors(
      surplus: Color.lerp(surplus, other.surplus, t)!,
      onSurplus: Color.lerp(onSurplus, other.onSurplus, t)!,
      surplusContainer: Color.lerp(surplusContainer, other.surplusContainer, t)!,
      onSurplusContainer: Color.lerp(onSurplusContainer, other.onSurplusContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer: Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      onDangerContainer: Color.lerp(onDangerContainer, other.onDangerContainer, t)!,
      points: Color.lerp(points, other.points, t)!,
      pointsContainer: Color.lerp(pointsContainer, other.pointsContainer, t)!,
      onPointsContainer: Color.lerp(onPointsContainer, other.onPointsContainer, t)!,
      health: Color.lerp(health, other.health, t)!,
      healthContainer: Color.lerp(healthContainer, other.healthContainer, t)!,
      onHealthContainer: Color.lerp(onHealthContainer, other.onHealthContainer, t)!,
      recoveryBanner: Color.lerp(recoveryBanner, other.recoveryBanner, t)!,
      onRecoveryBanner: Color.lerp(onRecoveryBanner, other.onRecoveryBanner, t)!,
      amoledBorder: Color.lerp(amoledBorder, other.amoledBorder, t)!,
      isAmoled: t < 0.5 ? isAmoled : other.isAmoled,
    );
  }
}

extension CatasaSemanticContextX on BuildContext {
  CatasaSemanticColors get semanticColors =>
      Theme.of(this).extension<CatasaSemanticColors>()!;
}
