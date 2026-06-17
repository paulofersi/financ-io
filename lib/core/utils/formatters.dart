import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final _currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  static final _date = DateFormat('dd MMM, yyyy', 'pt_BR');
  static final _dateTime = DateFormat("dd MMM, HH:mm", 'pt_BR');
  static final _monthYear = DateFormat('MMMM yyyy', 'pt_BR');

  static String currency(double value) => _currency.format(value);

  static String date(DateTime date) => _date.format(date);

  static String dateTime(DateTime date) => _dateTime.format(date);

  static String monthYear(DateTime date) => _monthYear.format(date);

  static String relativeDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Hoje, ${DateFormat('HH:mm').format(date)}';
    if (diff.inDays == 1) return 'Ontem, ${DateFormat('HH:mm').format(date)}';
    return _dateTime.format(date);
  }
}
