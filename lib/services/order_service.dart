
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/order.dart';

class OrderService {
  OrderService._();

  static final OrderService instance = OrderService._();

  static const String _dbName = 'griya_sasa.db';
  static const String _table = 'orders';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Database? _db;

  // Membuka database SQLite untuk Android.
  Future<Database> get _database async {
    if (kIsWeb) {
      throw UnsupportedError(
        'SQLite tidak digunakan pada platform Web.',
      );
    }

    if (_db != null) return _db!;

    final path = p.join(
      await getDatabasesPath(),
      _dbName,
    );

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL,
            code TEXT NOT NULL UNIQUE,
            created_at TEXT NOT NULL,
            customer_name TEXT NOT NULL,
            phone TEXT NOT NULL,
            start_date TEXT NOT NULL,
            address TEXT NOT NULL,
            id_type TEXT NOT NULL,
            id_number TEXT NOT NULL,
            payment_method TEXT NOT NULL,
            note TEXT,
            items TEXT NOT NULL,
            total INTEGER NOT NULL,
            status TEXT NOT NULL
          )
        ''');
      },
    );

    return _db!;
  }

  // Memastikan pengguna sudah login.
  void _checkUser(String userId) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null || currentUser.uid != userId) {
      throw Exception(
        'Akun tidak valid. Silakan login kembali.',
      );
    }
  }

  // Menyimpan pesanan ke Firebase dan SQLite Android.
  Future<void> insertOrder(
    String userId,
    Order order,
  ) async {
    _checkUser(userId);

    await _firestore
        .collection('orders')
        .doc(order.code)
        .set(order.toFirestore(userId));

    if (kIsWeb) return;

    final db = await _database;

    await db.insert(
      _table,
      {
        ...order.toMap(),
        'user_id': userId,
      },
    );
  }

  // Mengambil riwayat dari Firebase.
  // Berlaku untuk Edge maupun Android.
  Future<List<Order>> getOrders(String userId) async {
    _checkUser(userId);

    final snapshot = await _firestore
        .collection('orders')
        .where('user_id', isEqualTo: userId)
        .get();

    final orders = snapshot.docs.map((document) {
      return Order.fromFirestore(document.data());
    }).toList();

    // Urutkan transaksi terbaru di bagian atas.
    orders.sort(
      (a, b) => b.createdAt.compareTo(a.createdAt),
    );

    return orders;
  }

  // Memperbarui pesanan.
  Future<int> updateOrder(
    String userId,
    Order order,
  ) async {
    _checkUser(userId);

    final document = _firestore
        .collection('orders')
        .doc(order.code);

    final snapshot = await document.get();

    if (!snapshot.exists) {
      throw Exception(
        'Pesanan tidak ditemukan di Firebase.',
      );
    }

    if (snapshot.data()?['user_id'] != userId) {
      throw Exception(
        'Anda tidak memiliki akses ke pesanan ini.',
      );
    }

    await document.update(
      order.toFirestore(userId),
    );

    if (kIsWeb) return 1;

    final db = await _database;

    return db.update(
      _table,
      order.toMap(),
      where: 'code = ? AND user_id = ?',
      whereArgs: [order.code, userId],
    );
  }

  // Menghapus pesanan.
  Future<int> deleteOrder(
    String userId,
    String orderCode,
  ) async {
    _checkUser(userId);

    final document = _firestore
        .collection('orders')
        .doc(orderCode);

    final snapshot = await document.get();

    if (snapshot.exists) {
      if (snapshot.data()?['user_id'] != userId) {
        throw Exception(
          'Anda tidak memiliki akses ke pesanan ini.',
        );
      }

      await document.delete();
    }

    if (kIsWeb) return 1;

    final db = await _database;

    return db.delete(
      _table,
      where: 'code = ? AND user_id = ?',
      whereArgs: [orderCode, userId],
    );
  }
}
