class NumberFormat {
  final String pattern;

  NumberFormat([this.pattern = '#,##0']);

  String format(num value) {
    final isNegative = value < 0;
    final absVal = value.abs().toInt();
    final str = absVal.toString();
    final buffer = StringBuffer();
    int count = 0;

    for (int i = str.length - 1; i >= 0; i--) {
      count++;
      buffer.write(str[i]);
      if (count % 3 == 0 && i > 0) {
        buffer.write(',');
      }
    }

    final formatted = buffer.toString().split('').reversed.join();
    return isNegative ? '-$formatted' : formatted;
  }
}

class DateFormat {
  final String pattern;

  DateFormat([this.pattern = 'MMM dd, yyyy']);

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  String format(DateTime dt) {
    final month = _months[dt.month - 1];
    final day = dt.day.toString().padLeft(2, '0');
    final year = dt.year.toString();
    final hour12 = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final hourStr = hour12.toString().padLeft(2, '0');
    final minuteStr = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';

    if (pattern.contains('yyyy') && (pattern.contains('hh:mm') || pattern.contains('a'))) {
      return '$month $day, $year • $hourStr:$minuteStr $ampm';
    } else if (pattern.contains('MMM dd, hh:mm a')) {
      return '$month $day, $hourStr:$minuteStr $ampm';
    } else if (pattern.contains('MMM dd • hh:mm a')) {
      return '$month $day • $hourStr:$minuteStr $ampm';
    } else if (pattern == 'hh:mm a') {
      return '$hourStr:$minuteStr $ampm';
    } else if (pattern.contains('MMM dd, yyyy')) {
      return '$month $day, $year';
    } else if (pattern.contains('MMM dd')) {
      return '$month $day';
    }
    return '${dt.month}/${dt.day}/${dt.year}';
  }
}
