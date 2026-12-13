import 'package:flutter_test/flutter_test.dart';
import 'package:griya_sasa_rental/models/order.dart';

void main() {
  test('Order toMap dan fromMap konsisten', () {
    final order = Order(
      code: 'GS261212120000',
      createdAt: DateTime(2026, 12, 12, 12),
      customerName: 'Ikriz Syabilla',
      phone: '081234567890',
      startDate: DateTime(2026, 12, 20),
      address: 'Jl. Contoh No. 1, Jambi',
      idType: 'KTP',
      idNumber: '1234567890123456',
      paymentMethod: 'QRIS',
      note: '',
      items: const [
        OrderItem(name: 'Baju A', size: 'M', days: 2, pricePerDay: 100000),
      ],
      total: 200000,
      status: 'Menunggu Konfirmasi',
    );

    final copy = Order.fromMap(order.toMap());

    expect(copy.code, order.code);
    expect(copy.items.length, 1);
    expect(copy.items.first.subtotal, 200000);
    expect(copy.total, 200000);
    expect(copy.startDate, order.startDate);
  });

  test('kode transaksi berformat GS + tanggal + jam', () {
    final code = Order.generateCode(DateTime(2026, 12, 12, 9, 5, 3));
    expect(code, 'GS261212090503');
  });
}
