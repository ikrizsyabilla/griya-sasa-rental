
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/cart_provider.dart';
import '../services/order_service.dart';
import '../utils/formatters.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const _idTypes = ['KTP', 'SIM', 'Kartu Pelajar'];
  static const _paymentMethods = [
    'Transfer Bank',
    'QRIS',
    'Bayar di Tempat',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _idNumberCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  DateTime? _startDate;
  String _idType = _idTypes.first;
  String? _payment;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl.text =
        FirebaseAuth.instance.currentUser?.displayName ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _dateCtrl.dispose();
    _addressCtrl.dispose();
    _idNumberCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  String? _validateName(String? v) {
    final value = v?.trim() ?? '';

    if (value.isEmpty) return 'Nama pemesan wajib diisi';
    if (value.length < 3) return 'Nama minimal 3 karakter';

    return null;
  }

  String? _validatePhone(String? v) {
    final phone = v?.trim() ?? '';

    if (phone.isEmpty) {
      return 'Nomor HP/WhatsApp wajib diisi';
    }

    if (!RegExp(r'^\+?[0-9]+$').hasMatch(phone)) {
      return 'Nomor hanya boleh berisi angka';
    }

    if (!RegExp(r'^(\+62|62|0)8[0-9]{8,11}$').hasMatch(phone)) {
      return 'Format nomor tidak valid';
    }

    return null;
  }

  String? _validateAddress(String? v) {
    final value = v?.trim() ?? '';

    if (value.isEmpty) return 'Alamat wajib diisi';
    if (value.length < 10) {
      return 'Alamat terlalu singkat (minimal 10 karakter)';
    }

    return null;
  }

  String? _validateIdNumber(String? v) {
    final value = v?.trim() ?? '';

    if (value.isEmpty) {
      return 'Nomor identitas wajib diisi';
    }

    switch (_idType) {
      case 'KTP':
        return RegExp(r'^[0-9]{16}$').hasMatch(value)
            ? null
            : 'Nomor KTP harus 16 digit angka';

      case 'SIM':
        return RegExp(r'^[0-9]{12}$').hasMatch(value)
            ? null
            : 'Nomor SIM harus 12 digit angka';

      default:
        return value.length >= 5
            ? null
            : 'Nomor identitas minimal 5 karakter';
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      helpText: 'Tanggal mulai sewa',
    );

    if (picked != null && mounted) {
      setState(() {
        _startDate = picked;
        _dateCtrl.text = formatDate(picked);
      });
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (_saving) return;

    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan login terlebih dahulu.'),
        ),
      );
      return;
    }

    final cart = context.read<CartProvider>();

    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Keranjang masih kosong.'),
        ),
      );
      return;
    }

    final now = DateTime.now();

    final order = Order(
      code: Order.generateCode(now),
      createdAt: now,
      customerName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      startDate: _startDate!,
      address: _addressCtrl.text.trim(),
      idType: _idType,
      idNumber: _idNumberCtrl.text.trim(),
      paymentMethod: _payment!,
      note: _noteCtrl.text.trim(),
      items: [
        for (final item in cart.items)
          OrderItem(
            name: item.product.name,
            size: item.size,
            days: item.days,
            pricePerDay: item.product.pricePerDay,
          ),
      ],
      total: cart.totalPrice,
      status: 'Menunggu Konfirmasi',
    );

    setState(() {
      _saving = true;
    });

    try {
      // Simpan pesanan ke Firestore dan SQLite.
      await OrderService.instance.insertOrder(
        user.uid,
        order,
      );

      if (!mounted) return;

      // Kosongkan keranjang setelah penyimpanan berhasil.
      cart.clear();

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(order: order),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('GAGAL MENYIMPAN PESANAN: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pesanan gagal disimpan: $e'),
          duration: const Duration(seconds: 8),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SectionTitle('Ringkasan Pesanan'),

                Card(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        for (final item in cart.items)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.product.name}\n'
                                    'Ukuran ${item.size} - '
                                    '${item.days} hari',
                                  ),
                                ),
                                Text(formatRupiah(item.subtotal)),
                              ],
                            ),
                          ),

                        const Divider(),

                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Total sewa',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              formatRupiah(cart.totalPrice),
                              style: const TextStyle(
                                color: Color(0xFF7B2D26),
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                _SectionTitle('Data Penyewa'),

                TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama pemesan',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: _validateName,
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'[0-9+]'),
                    ),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Nomor HP / WhatsApp',
                    hintText: '081234567890',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: _validatePhone,
                ),

                _SectionTitle('Jadwal & Alamat'),

                TextFormField(
                  controller: _dateCtrl,
                  readOnly: true,
                  onTap: _pickDate,
                  decoration: const InputDecoration(
                    labelText: 'Tanggal mulai sewa',
                    prefixIcon: Icon(Icons.event_outlined),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty)
                          ? 'Tanggal mulai sewa wajib dipilih'
                          : null,
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _addressCtrl,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Alamat pengambilan / pengiriman',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: _validateAddress,
                ),

                _SectionTitle('Jaminan / Identitas'),

                Wrap(
                  spacing: 8,
                  children: [
                    for (final type in _idTypes)
                      ChoiceChip(
                        label: Text(type),
                        selected: _idType == type,
                        onSelected: (_) {
                          setState(() {
                            _idType = type;
                            _idNumberCtrl.clear();
                          });
                        },
                      ),
                  ],
                ),

                const SizedBox(height: 12),

                TextFormField(
                  controller: _idNumberCtrl,
                  keyboardType: _idType == 'Kartu Pelajar'
                      ? TextInputType.text
                      : TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Nomor $_idType',
                    prefixIcon: const Icon(Icons.badge_outlined),
                  ),
                  validator: _validateIdNumber,
                ),

                _SectionTitle('Pembayaran'),

                FormField<String>(
                  autovalidateMode:
                      AutovalidateMode.onUserInteraction,
                  validator: (_) => _payment == null
                      ? 'Pilih metode pembayaran'
                      : null,
                  builder: (state) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final method in _paymentMethods)
                            ChoiceChip(
                              label: Text(method),
                              selected: _payment == method,
                              onSelected: (_) {
                                setState(() {
                                  _payment = method;
                                });
                                state.didChange(method);
                              },
                            ),
                        ],
                      ),

                      if (state.hasError)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: 8,
                            left: 12,
                          ),
                          child: Text(
                            state.errorText!,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .error,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed:
                (cart.isEmpty || _saving) ? null : _submit,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check_circle_outline),
            label: Text(
              _saving
                  ? 'Menyimpan Pesanan...'
                  : 'Buat Pesanan - '
                      '${formatRupiah(cart.totalPrice)}',
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 20,
        bottom: 8,
      ),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF7B2D26),
            ),
      ),
    );
  }
}
