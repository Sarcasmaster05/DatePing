class ExpiryCalculator {
  ExpiryCalculator._();

  /// Adds [months] to [manufacturingDate] to get the expiry date.
  static DateTime calculate(DateTime manufacturingDate, int months) {
    int newMonth = manufacturingDate.month + months;
    int newYear = manufacturingDate.year + (newMonth - 1) ~/ 12;
    newMonth = ((newMonth - 1) % 12) + 1;

    // Clamp day to valid range for the new month
    int maxDay = _daysInMonth(newYear, newMonth);
    int newDay = manufacturingDate.day > maxDay ? maxDay : manufacturingDate.day;

    return DateTime(newYear, newMonth, newDay);
  }

  static int _daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  /// Parses the duration label (e.g. "6 Months") and returns months as int.
  static int parseDurationLabel(String label) {
    final match = RegExp(r'(\d+)').firstMatch(label);
    return match != null ? int.parse(match.group(1)!) : 0;
  }
}
