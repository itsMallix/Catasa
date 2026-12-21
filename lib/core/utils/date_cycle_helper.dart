/// Pure-Dart timezone-safe local date & budget cycle calculator.
///
/// Handles:
/// - Daily keys (`YYYY-MM-DD`)
/// - Configurable week-start weekly keys (`YYYY-Www`)
/// - Payday-aware monthly cycles (`YYYY-MM`, safely clamping days 29/30/31 in shorter months)
class DateCycleHelper {
  DateCycleHelper._();

  static const List<String> _indonesianMonthsShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _indonesianMonthsFull = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _indonesianDays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  /// Returns a midnight-normalized local [DateTime].
  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Returns `23:59:59.999` local time for [date].
  static DateTime endOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

  /// Days in [month] of [year] (handles leap years accurately).
  static int daysInMonth(int year, int month) {
    final nextMonth = month == 12 ? DateTime(year + 1, 1, 1) : DateTime(year, month + 1, 1);
    return nextMonth.subtract(const Duration(days: 1)).day;
  }

  /// Clamps [day] into valid range `1..daysInMonth(year, month)`.
  static DateTime clampedDate(int year, int month, int day) {
    final maxDay = daysInMonth(year, month);
    final safeDay = day.clamp(1, maxDay);
    return DateTime(year, month, safeDay);
  }

  /// Daily period key (`YYYY-MM-DD`).
  static String dailyKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses a daily key (`YYYY-MM-DD`) back to local midnight [DateTime].
  static DateTime parseDailyKey(String key) {
    final parts = key.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Start of the week containing [date], where [weekStartDay] follows
  /// `DateTime.monday` (1) .. `DateTime.sunday` (7).
  static DateTime startOfWeek(DateTime date, {int weekStartDay = DateTime.monday}) {
    final day = startOfDay(date);
    final diff = (day.weekday - weekStartDay + 7) % 7;
    return day.subtract(Duration(days: diff));
  }

  /// End of the week containing [date] (inclusive, `23:59:59.999`).
  static DateTime endOfWeek(DateTime date, {int weekStartDay = DateTime.monday}) {
    final start = startOfWeek(date, weekStartDay: weekStartDay);
    return endOfDay(start.add(const Duration(days: 6)));
  }

  /// Weekly period key (`YYYY-Www`) anchored on the week start date.
  static String weeklyKey(DateTime date, {int weekStartDay = DateTime.monday}) {
    final start = startOfWeek(date, weekStartDay: weekStartDay);
    final jan1 = DateTime(start.year, 1, 1);
    final dayOfYear = start.difference(jan1).inDays;
    final weekNumber = (dayOfYear ~/ 7) + 1;
    return '${start.year}-W${weekNumber.toString().padLeft(2, '0')}';
  }

  /// Returns `(start, end)` of the payday-based monthly cycle containing [date].
  ///
  /// Example: if [paydayDay] is `25` and [date] is `Dec 21, 2026`, the active
  /// cycle runs `Nov 25, 2026 00:00:00` through `Dec 24, 2026 23:59:59.999`.
  /// If [paydayDay] is `31` in February (28 days), payday clamps to Feb 28.
  static ({DateTime start, DateTime end, String key}) monthlyCycle(
    DateTime date, {
    int paydayDay = 1,
  }) {
    final clampedPayday = paydayDay.clamp(1, 31);
    final day = startOfDay(date);

    final thisMonthStart = clampedDate(day.year, day.month, clampedPayday);
    late final DateTime cycleStart;
    late final DateTime nextCycleStart;

    if (!day.isBefore(thisMonthStart)) {
      cycleStart = thisMonthStart;
      final nextYear = day.month == 12 ? day.year + 1 : day.year;
      final nextMonth = day.month == 12 ? 1 : day.month + 1;
      nextCycleStart = clampedDate(nextYear, nextMonth, clampedPayday);
    } else {
      final prevYear = day.month == 1 ? day.year - 1 : day.year;
      final prevMonth = day.month == 1 ? 12 : day.month - 1;
      cycleStart = clampedDate(prevYear, prevMonth, clampedPayday);
      nextCycleStart = thisMonthStart;
    }

    final cycleEnd = endOfDay(nextCycleStart.subtract(const Duration(days: 1)));
    final key =
        '${cycleStart.year.toString().padLeft(4, '0')}-${cycleStart.month.toString().padLeft(2, '0')}';
    return (start: cycleStart, end: cycleEnd, key: key);
  }

  /// Number of calendar days in the active payday monthly cycle.
  static int daysInMonthlyCycle(DateTime date, {int paydayDay = 1}) {
    final cycle = monthlyCycle(date, paydayDay: paydayDay);
    return startOfDay(cycle.end).difference(cycle.start).inDays + 1;
  }

  /// Friendly Indonesian date header (`Hari Ini`, `Kemarin`, or `Senin, 19 Des`).
  static String formatDayHeader(DateTime date, DateTime now) {
    final target = startOfDay(date);
    final today = startOfDay(now);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Hari Ini';
    if (diff == 1) return 'Kemarin';
    final dayName = _indonesianDays[target.weekday - 1];
    final month = _indonesianMonthsShort[target.month - 1];
    if (target.year != today.year) {
      return '$dayName, ${target.day} $month ${target.year}';
    }
    return '$dayName, ${target.day} $month';
  }

  /// Formats `21 Des 2026`.
  static String formatShortDate(DateTime date) {
    return '${date.day} ${_indonesianMonthsShort[date.month - 1]} ${date.year}';
  }

  /// Formats `Desember 2026`.
  static String formatMonthYear(DateTime date) {
    return '${_indonesianMonthsFull[date.month - 1]} ${date.year}';
  }

  /// Formats `HH:mm`.
  static String formatTime(DateTime date) {
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Returns `true` if [a] and [b] fall on the same local calendar day.
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
