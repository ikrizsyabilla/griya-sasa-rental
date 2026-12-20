
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'admin_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Future<bool> _isAdmin(String uid) async {
    final document = await FirebaseFirestore.instance
        .collection('admin')
        .doc(uid)
        .get();

    return document.data()?['role'] == 'admin';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Terjadi kesalahan saat memeriksa login.'),
            ),
          );
        }

        final user = snapshot.data;

        // Belum login: tampilkan halaman login pelanggan.
        if (user == null) {
          return const LoginScreen();
        }

        // Periksa role akun dari Firestore.
        return FutureBuilder<bool>(
          future: _isAdmin(user.uid),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (roleSnapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Gagal memeriksa akses akun.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            AuthService().signOut();
                          },
                          child: const Text('Keluar'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            // Akun Admin masuk ke dashboard Admin.
            if (roleSnapshot.data == true) {
              return const AdminScreen();
            }

            // Akun pelanggan masuk ke halaman pelanggan.
            return const HomeScreen();
          },
        );
      },
    );
  }
}
