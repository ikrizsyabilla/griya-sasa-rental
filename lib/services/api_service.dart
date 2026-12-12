import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

/// Galat yang pesannya aman ditampilkan langsung ke pengguna.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// Mengambil katalog baju adat dari REST API (file JSON di GitHub).
class ApiService {
  static const String productsUrl =
      'https://raw.githubusercontent.com/ikrizsyabilla/griya-sasa-api/main/products.json';

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await http
          .get(Uri.parse(productsUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw ApiException('Server mengembalikan kode ${response.statusCode}.');
      }

      // utf8.decode agar karakter Indonesia terbaca benar.
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Koneksi terlalu lambat. Silakan coba lagi.');
    } on FormatException {
      throw ApiException('Format data dari server tidak valid.');
    } on TypeError {
      throw ApiException('Struktur data dari server tidak sesuai.');
    } catch (_) {
      throw ApiException('Tidak ada koneksi internet atau server tidak terjangkau.');
    }
  }
}
