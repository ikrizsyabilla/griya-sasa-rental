import 'dart:convert';

/// Satu baris barang di dalam pesanan (salinan data saat checkout).
class OrderItem {
  final String name;
  final String size;
  final int days;
  final int pricePerDay;

  const OrderItem({
    required this.name,
    required this.size,
    required this.days,
    required this.pricePerDay,
  });

  int get subtotal => pricePerDay * days;

  Map<String, dynamic> toJson() => {
        'name': name,
        'size': size,
        'days': days,
        'pricePerDay': pricePerDay,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        name: json['name'] as String,
        size: json['size'] as String,
        days: (json['days'] as num).toInt(),
        pricePerDay: (json['pricePerDay'] as num).toInt(),
      );
}

/// Data transaksi sewa. toMap()/fromMap() disiapkan untuk penyimpanan
/// database (sqflite) pada tahap riwayat transaksi.
class Order {
  final String code;
  final DateTime createdAt;
  final String customerName;
  final String phone;
  final DateTime startDate;
  final String address;
  final String idType;
  final String idNumber;
  final String paymentMethod;
  final String note;
  final List<OrderItem> items;
  final int total;
  final String status;

  Order({
    required this.code,
    required this.createdAt,
    required this.customerName,
    required this.phone,
    required this.startDate,
    required this.address,
    required this.idType,
    required this.idNumber,
    required this.paymentMethod,
    required this.note,
    required this.items,
    required this.total,
    required this.status,
  });

  /// Kode transaksi dari waktu, contoh: GS261212090503
  static String generateCode(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'GS${two(t.year % 100)}${two(t.month)}${two(t.day)}'
        '${two(t.hour)}${two(t.minute)}${two(t.second)}';
  }

  Map<String, dynamic> toMap() => {
        'code': code,
        'created_at': createdAt.toIso8601String(),
        'customer_name': customerName,
        'phone': phone,
        'start_date': startDate.toIso8601String(),
        'address': address,
        'id_type': idType,
        'id_number': idNumber,
        'payment_method': paymentMethod,
        'note': note,
        'items': jsonEncode(items.map((e) => e.toJson()).toList()),
        'total': total,
        'status': status,
      };

  factory Order.fromMap(Map<String, dynamic> map) => Order(
        code: map['code'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
        customerName: map['customer_name'] as String,
        phone: map['phone'] as String,
        startDate: DateTime.parse(map['start_date'] as String),
        address: map['address'] as String,
        idType: map['id_type'] as String,
        idNumber: map['id_number'] as String,
        paymentMethod: map['payment_method'] as String,
        note: (map['note'] ?? '') as String,
        items: (jsonDecode(map['items'] as String) as List)
            .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        total: (map['total'] as num).toInt(),
        status: map['status'] as String,
      );
}
