import 'package:intl/intl.dart';

/// Mengubah angka 175000 menjadi "Rp 175.000".
String formatRupiah(int value) {
  return NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  ).format(value);
}
