import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/auth_background.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final bool adminMode;

  const LoginScreen({
    super.key,
    this.adminMode = false,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _auth = AuthService();

  bool _loading = false;
  bool _hidePass = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await _auth.signIn(
        _emailCtrl.text.trim(),
        _passCtrl.text,
      );

      // Jika halaman ini khusus Admin, periksa role di Firestore.
      if (widget.adminMode) {
        final user = FirebaseAuth.instance.currentUser;

        if (user == null) {
          _showMessage('Login gagal. Silakan coba kembali.');
          return;
        }

        final adminDoc = await FirebaseFirestore.instance
            .collection('admin')
            .doc(user.uid)
            .get();

        final role = adminDoc.data()?['role'];

        if (role != 'admin') {
          await _auth.signOut();

          _showMessage(
            'Akun ini bukan akun Admin. Silakan gunakan akun Admin.',
          );
          return;
        }

        // AuthGate akan mengarahkan ke Dashboard Admin.
        if (mounted) {
          Navigator.of(context).pop();
        }
      }

      // Untuk Customer, AuthGate otomatis membuka HomeScreen.
    } on FirebaseAuthException catch (e) {
      _showMessage(AuthService.messageFromCode(e.code));
    } catch (e) {
      _showMessage('Terjadi kesalahan: $e');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.adminMode;

    return Scaffold(
      body: AuthBackground(
        child: SafeArea(
          child: Stack(
            children: [
              // Tombol kembali pada halaman login Admin.
              if (isAdmin)
                Positioned(
                  top: 4,
                  left: 8,
                  child: IconButton(
                    tooltip: 'Kembali',
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),

              // Ikon Admin tersembunyi pada login Customer.
              if (!isAdmin)
                Positioned(
                  top: 4,
                  right: 8,
                  child: IconButton(
                    tooltip: 'Akses Admin',
                    icon: const Icon(
                      Icons.admin_panel_settings_outlined,
                      color: Colors.white70,
                      size: 23,
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(
                            adminMode: true,
                          ),
                        ),
                      );
                    },
                  ),
                ),

              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 40,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.checkroom,
                          size: 56,
                          color: Color(0xFFE0B74C),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Griya Sasa',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Sewa Baju Adat Jambi, Jawa & Bugis',
                          style: TextStyle(
                            color: Color(0xFFFDFAEE),
                          ),
                        ),
                        const SizedBox(height: 40),
                        Card(
                          elevation: 6,
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  Text(
                                    isAdmin
                                        ? 'Login Admin'
                                        : 'Selamat datang',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(height: 20),
                                  TextFormField(
                                    controller: _emailCtrl,
                                    keyboardType:
                                        TextInputType.emailAddress,
                                    decoration: const InputDecoration(
                                      labelText: 'Email',
                                      prefixIcon:
                                          Icon(Icons.email_outlined),
                                    ),
                                    validator: (v) {
                                      if (v == null ||
                                          v.trim().isEmpty) {
                                        return 'Email wajib diisi';
                                      }

                                      final ok = RegExp(
                                        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                      ).hasMatch(v.trim());

                                      return ok
                                          ? null
                                          : 'Format email tidak valid';
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: _passCtrl,
                                    obscureText: _hidePass,
                                    decoration: InputDecoration(
                                      labelText: 'Kata sandi',
                                      prefixIcon:
                                          const Icon(Icons.lock_outline),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _hidePass
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _hidePass = !_hidePass;
                                          });
                                        },
                                      ),
                                    ),
                                    validator: (v) {
                                      if (v == null || v.isEmpty) {
                                        return 'Kata sandi wajib diisi';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 24),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 48,
                                    child: FilledButton(
                                      onPressed:
                                          _loading ? null : _submit,
                                      child: _loading
                                          ? const SizedBox(
                                              height: 20,
                                              width: 20,
                                              child:
                                                  CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Text('Masuk'),
                                    ),
                                  ),

                                  // Pendaftaran hanya untuk Customer.
                                  if (!isAdmin)
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const RegisterScreen(),
                                          ),
                                        );
                                      },
                                      child: const Text(
                                        'Belum punya akun? Daftar',
                                      ),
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
            ],
          ),
        ),
      ),
    );
  }
}