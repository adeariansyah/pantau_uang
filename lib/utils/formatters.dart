import 'package:intl/intl.dart';

abstract final class AppFormatters {
  static final NumberFormat _idrFormat = .currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  static const List<String> _indonesianMonths = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MEI',
    'JUN',
    'JUL',
    'AGU',
    'SEP',
    'OKT',
    'NOV',
    'DES',
  ];

  // ubah angka menjadi format rupiah
  static String formatCurrency(num amount) {
    return _idrFormat.format(amount);
  }

  // format nominal sesuai jenis transaksi
  static String formatTransactionAmount(num amount, String type) {
    final formatted = _idrFormat.format(amount.abs());
    return switch (type) {
      'income' => '+$formatted',
      'expense' => '-$formatted',
      _ => formatted,
    };
  }

  // label header tanggal di halaman riwayat
  static String formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime(date.year, date.month, date.day);

    final dayMonth = '${target.day} ${_indonesianMonths[target.month - 1]}';

    if (target == today) {
      return 'HARI INI - $dayMonth';
    } else if (target == yesterday) {
      return 'KEMARIN - $dayMonth';
    } else if (target.year == today.year) {
      return dayMonth;
    } else {
      return '$dayMonth ${target.year}';
    }
  }

  // format tanggal untuk kolom input form
  static String formatInputDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}
