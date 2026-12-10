import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/auth_background.dart';

/// Beranda sementara. Katalog REST API akan ditambahkan di tahap berikutnya.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    return Scaffold(
      body: AuthBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: 'Keluar',
                    icon: const Icon(Icons.logout, color: Colors.white),
                    onPressed: auth.signOut, // AuthGate otomatis kembali ke Login
                  ),
                ),
                StreamBuilder<User?>(
                  stream: auth.userChanges,
                  initialData: auth.currentUser,
                  builder: (context, snapshot) {
                    final user = snapshot.data;
                    final name = (user?.displayName?.trim().isNotEmpty ?? false)
                        ? user!.displayName!
                        : (user?.email ?? 'Pengguna');
                    return Text(
                      'Halo, $name!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 4),
                const Text(
                  'Selamat datang di Griya Sasa',
                  style: TextStyle(color: Color(0xFFFDFAEE)),
                ),
                const SizedBox(height: 56),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Card(
                    elevation: 6,
                    clipBehavior: Clip.antiAlias,
                    color: const Color(0xFFFCF3E6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Image.asset(
                            'assets/images/logo.jpeg',
                            height: 240,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.image_not_supported_outlined,
                              size: 64,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Katalog baju adat segera hadir',
                            style: TextStyle(color: Color(0xFF7B2D26)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}