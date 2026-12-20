
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/order_service.dart';
import '../utils/formatters.dart';
import '../widgets/state_message.dart';
import 'order_success_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<Order>> _future;

  String get _userId =>
      FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Order>> _load() {
    return OrderService.instance.getOrders(_userId);
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _deleteOrder(Order order) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Pesanan?'),
        content: Text(
          'Apakah kamu yakin ingin menghapus pesanan ${order.code}?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await OrderService.instance.deleteOrder(
        _userId,
        order.code,
      );

      if (!mounted) return;

      _reload();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesanan berhasil dihapus'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus pesanan: $e'),
        ),
      );
    }
  }

  Future<void> _editOrder(Order order) async {
    final nameController =
        TextEditingController(text: order.customerName);
    final phoneController =
        TextEditingController(text: order.phone);
    final addressController =
        TextEditingController(text: order.address);
    final noteController =
        TextEditingController(text: order.note);

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Pesanan'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Pemesan',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Nama tidak boleh kosong'
                          : null,
                ),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Nomor HP',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Nomor HP tidak boleh kosong'
                          : null,
                ),
                TextFormField(
                  controller: addressController,
                  decoration: const InputDecoration(
                    labelText: 'Alamat',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Alamat tidak boleh kosong'
                          : null,
                ),
                TextFormField(
                  controller: noteController,
                  decoration: const InputDecoration(
                    labelText: 'Catatan',
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (result != true || !mounted) {
      nameController.dispose();
      phoneController.dispose();
      addressController.dispose();
      noteController.dispose();
      return;
    }

    try {
      final updatedOrder = Order(
        code: order.code,
        createdAt: order.createdAt,
        customerName: nameController.text.trim(),
        phone: phoneController.text.trim(),
        startDate: order.startDate,
        address: addressController.text.trim(),
        idType: order.idType,
        idNumber: order.idNumber,
        paymentMethod: order.paymentMethod,
        note: noteController.text.trim(),
        items: order.items,
        total: order.total,
        status: order.status,
      );

      final count = await OrderService.instance.updateOrder(
        _userId,
        updatedOrder,
      );

      if (!mounted) return;

      _reload();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            count > 0
                ? 'Pesanan berhasil diperbarui'
                : 'Pesanan tidak ditemukan',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengedit pesanan: $e'),
        ),
      );
    } finally {
      nameController.dispose();
      phoneController.dispose();
      addressController.dispose();
      noteController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        actions: [
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: FutureBuilder<List<Order>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return StateMessage(
              icon: Icons.error_outline,
              title: 'Gagal memuat riwayat',
              message: snapshot.error.toString(),
              actionLabel: 'Coba Lagi',
              onAction: _reload,
            );
          }

          final orders = snapshot.data ?? <Order>[];

          if (orders.isEmpty) {
            return const StateMessage(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada transaksi',
              message: 'Pesanan yang kamu buat akan muncul di sini.',
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final order = orders[index];

                  return _OrderTile(
                    order: order,
                    onEdit: () => _editOrder(order),
                    onDelete: () => _deleteOrder(order),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final Order order;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _OrderTile({
    required this.order,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final first =
        order.items.isNotEmpty ? order.items.first.name : '-';

    final more =
        order.items.length > 1
            ? ' +${order.items.length - 1} lainnya'
            : '';

    return Card(
      elevation: 2,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OrderSuccessScreen(
                    order: order,
                    fromHistory: true,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          order.code,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1D6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          order.status,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF8A6A2F),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatDateTime(order.createdAt),
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('$first$more'),
                  const SizedBox(height: 8),
                  Text(
                    formatRupiah(order.total),
                    style: const TextStyle(
                      color: Color(0xFF7B2D26),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Edit'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 18,
                  ),
                  label: const Text('Hapus'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
