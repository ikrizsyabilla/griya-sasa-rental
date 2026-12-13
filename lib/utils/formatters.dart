import 'package:intl/intl.dart';

/// Mengubah angka 175000 menjadi "Rp 175.000".
String formatRupiah(int value) {
  return NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  ).format(value);
}

/// Contoh: 12/12/2026
String formatDate(DateTime date) => DateFormat('dd/MM/yyyy').format(date);

/// Contoh: 12/12/2026 14:30
String formatDateTime(DateTime date) =>
    DateFormat('dd/MM/yyyy HH:mm').format(date);
