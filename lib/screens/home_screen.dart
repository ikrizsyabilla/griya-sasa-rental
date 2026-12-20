import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../services/auth_service.dart';
import '../widgets/cart_button.dart';
import 'catalog_screen.dart';
import 'history_screen.dart';

/// Beranda: sapaan pengguna + katalog baju dari REST API.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Griya Sasa'),
        actions: [
          IconButton(
            tooltip: 'Riwayat transaksi',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
          const CartButton(),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<CartProvider>().clear(); // kosongkan keranjang
              auth.signOut(); // AuthGate otomatis kembali ke Login
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFF7B2D26),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/logo.jpeg',
                    width: 64,
                    height: 64,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const SizedBox(
                      width: 64,
                      height: 64,
                      child: Icon(Icons.checkroom, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StreamBuilder<User?>(
                    stream: auth.userChanges,
                    initialData: auth.currentUser,
                    builder: (context, snapshot) {
                      final user = snapshot.data;
                      final name =
                          (user?.displayName?.trim().isNotEmpty ?? false)
                              ? user!.displayName!
                              : (user?.email ?? 'Pengguna');
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, $name!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Pilih busana adat untuk acaramu',
                            style: TextStyle(color: Color(0xFFFDFAEE)),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Expanded(child: CatalogScreen()),
        ],
      ),
    );
  }
}
