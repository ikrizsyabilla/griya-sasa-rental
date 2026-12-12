import 'product.dart';

/// Satu baris di keranjang: baju + ukuran + durasi sewa (hari).
class CartItem {
  final Product product;
  final String size;
  int days;

  CartItem({required this.product, required this.size, this.days = 1});

  /// Total harga baris ini = tarif per hari x jumlah hari.
  int get subtotal => product.pricePerDay * days;
}
