import 'package:intl/intl.dart';

abstract final class AppFormatters {
  static final NumberFormat _idrFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  static String formatCurrency(num amount) {
    return _idrFormat.format(amount);
  }

  static String formatInputDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}
