import 'package:flutter_test/flutter_test.dart';
import 'package:griya_sasa_rental/models/product.dart';

void main() {
  test('Product.fromJson dan toJson konsisten', () {
    final json = {
      'id': 'jmb-01',
      'name': 'Pengantin Jambi Pria',
      'category': 'Jambi',
      'pricePerDay': 175000,
      'sizes': ['M', 'L'],
      'stock': 3,
      'description': 'Contoh',
      'imageUrl': '',
    };
    final product = Product.fromJson(json);
    expect(product.name, 'Pengantin Jambi Pria');
    expect(product.toJson(), json);
  });
}