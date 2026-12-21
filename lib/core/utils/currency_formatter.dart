/// Locale-safe integer currency formatter for IDR (and extensible currency codes).
///
/// Always accepts [int] minor units (whole Rupiah for IDR) to prevent
/// floating-point rounding drift.
class CurrencyFormatter {
  CurrencyFormatter._();

  /// Formats [amount] as `Rp 150.000` (or `-Rp 150.000`).
  static String formatIdr(
    int amount, {
    bool showSign = false,
    bool compact = false,
    bool hidden = false,
  }) {
    if (hidden) return 'Rp ••••••';

    final isNegative = amount < 0;
    final abs = amount.abs();
    final prefix = isNegative
        ? '-Rp '
        : (showSign && amount > 0 ? '+Rp ' : 'Rp ');

    if (compact) {
      return '$prefix${_formatCompactNumber(abs)}';
    }
    return '$prefix${formatGrouping(abs)}';
  }

  /// Formats an integer with Indonesian dot thousand separators (`1250000` -> `1.250.000`).
  static String formatGrouping(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    final len = digits.length;
    for (var i = 0; i < len; i++) {
      buffer.write(digits[i]);
      final remaining = len - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }
    return value < 0 ? '-${buffer.toString()}' : buffer.toString();
  }

  static String _formatCompactNumber(int abs) {
    if (abs >= 1000000000) {
      final v = abs / 1000000000;
      return '${_trimDecimal(v)}M';
    }
    if (abs >= 1000000) {
      final v = abs / 1000000;
      return '${_trimDecimal(v)}jt';
    }
    if (abs >= 10000) {
      final v = abs / 1000;
      return '${_trimDecimal(v)}rb';
    }
    return formatGrouping(abs);
  }

  static String _trimDecimal(double value) {
    final fixed = value.toStringAsFixed(1);
    return fixed.endsWith('.0')
        ? fixed.substring(0, fixed.length - 2)
        : fixed.replaceAll('.', ',');
  }

  /// Strips non-digits and parses a user-entered Rupiah string safely to [int].
  static int parseIdr(String raw) {
    final digitsOnly = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return 0;
    return int.tryParse(digitsOnly) ?? 0;
  }
}
