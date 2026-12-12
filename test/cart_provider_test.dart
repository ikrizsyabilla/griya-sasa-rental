import 'package:flutter_test/flutter_test.dart';
import 'package:griya_sasa_rental/models/product.dart';
import 'package:griya_sasa_rental/providers/cart_provider.dart';

Product _product(String id, int price) => Product(
      id: id,
      name: 'Baju $id',
      category: 'Jawa',
      pricePerDay: price,
      sizes: const ['M', 'L'],
      stock: 3,
      description: 'Contoh',
      imageUrl: '',
    );

void main() {
  test('menambah baju baru ke keranjang', () {
    final cart = CartProvider();
    cart.add(_product('a', 100000), 'M');
    expect(cart.itemCount, 1);
    expect(cart.totalPrice, 100000);
  });

  test('baju dan ukuran yang sama menambah durasi, bukan baris baru', () {
    final cart = CartProvider();
    final p = _product('a', 100000);
    cart.add(p, 'M');
    cart.add(p, 'M');
    expect(cart.itemCount, 1);
    expect(cart.items.first.days, 2);
    expect(cart.totalPrice, 200000);
  });

  test('ukuran berbeda menjadi baris baru', () {
    final cart = CartProvider();
    final p = _product('a', 100000);
    cart.add(p, 'M');
    cart.add(p, 'L');
    expect(cart.itemCount, 2);
  });

  test('durasi sewa tidak bisa kurang dari 1 hari', () {
    final cart = CartProvider();
    cart.add(_product('a', 100000), 'M');
    final item = cart.items.first;
    cart.decreaseDays(item);
    expect(item.days, 1);
  });

  test('total dihitung ulang setelah ubah durasi dan hapus item', () {
    final cart = CartProvider();
    cart.add(_product('a', 100000), 'M');
    cart.add(_product('b', 50000), 'L');
    cart.increaseDays(cart.items.first); // a: 2 hari = 200000
    expect(cart.totalPrice, 250000);
    cart.remove(cart.items.first);
    expect(cart.itemCount, 1);
    expect(cart.totalPrice, 50000);
  });
}
