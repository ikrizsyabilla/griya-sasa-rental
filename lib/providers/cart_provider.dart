import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// State keranjang sewa. Setiap perubahan memanggil notifyListeners()
/// sehingga semua widget yang mendengarkan (badge, halaman keranjang,
/// total harga) ikut diperbarui otomatis.
class CartProvider extends ChangeNotifier {
  static const int maxDays = 30;

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.length; // jumlah baris, dipakai untuk badge
  bool get isEmpty => _items.isEmpty;

  int get totalPrice =>
      _items.fold(0, (total, item) => total + item.subtotal);

  /// Menambah baju ke keranjang. Jika baju dan ukuran yang sama sudah ada,
  /// durasi sewanya bertambah 1 hari.
  void add(Product product, String size) {
    final index = _items
        .indexWhere((i) => i.product.id == product.id && i.size == size);
    if (index >= 0) {
      if (_items[index].days < maxDays) _items[index].days++;
    } else {
      _items.add(CartItem(product: product, size: size));
    }
    notifyListeners();
  }

  void increaseDays(CartItem item) {
    if (item.days < maxDays) {
      item.days++;
      notifyListeners();
    }
  }

  void decreaseDays(CartItem item) {
    if (item.days > 1) {
      item.days--;
      notifyListeners();
    }
  }

  void remove(CartItem item) {
    _items.remove(item);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
