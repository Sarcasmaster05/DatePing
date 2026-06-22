import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _displayFormat = DateFormat('dd/MM/yyyy');
  static final DateFormat _storageFormat = DateFormat('yyyy-MM-dd');

  static String formatDisplay(DateTime date) => _displayFormat.format(date);
  static String formatStorage(DateTime date) => _storageFormat.format(date);

  static DateTime? tryParseDisplay(String s) {
    try {
      return _displayFormat.parseStrict(s);
    } catch (_) {
      return null;
    }
  }

  static DateTime? tryParseAny(String s) {
    // Try common date formats from OCR
    final formats = [
      'dd/MM/yyyy',
      'MM/yyyy',
      'yyyy-MM-dd',
      'dd-MM-yyyy',
      'dd.MM.yyyy',
      'MMM yyyy',
      'MMMM yyyy',
      'yyyy/MM/dd',
    ];
    for (final fmt in formats) {
      try {
        return DateFormat(fmt).parseStrict(s.trim());
      } catch (_) {}
    }
    return null;
  }

  static String remainingDaysLabel(int days) {
    if (days < 0) return 'Expired ${-days} day${-days == 1 ? '' : 's'} ago';
    if (days == 0) return 'Expires today';
    if (days == 1) return 'Expires tomorrow';
    return 'Expires in $days days';
  }

  static String shortRemainingLabel(int days) {
    if (days < 0) return '${-days}d ago';
    if (days == 0) return 'Today';
    return '${days}d left';
  }
}
