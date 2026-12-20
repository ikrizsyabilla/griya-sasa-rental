
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  static const Color maroon = Color(0xFF7B2D26);

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
  }

  Future<void> _updateStatus(
    BuildContext context,
    String orderId,
    String status,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({'status': status});

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Status pesanan berhasil diperbarui.'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui status: $e')),
        );
      }
    }
  }

  String _value(dynamic value, [String fallback = '-']) {
    if (value == null || value.toString().isEmpty) {
      return fallback;
    }
    return value.toString();
  }

  String _formatDate(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();
      return '${date.day}/${date.month}/${date.year}';
    }

    if (value is String) {
      return value;
    }

    if (value is DateTime) {
      return '${value.day}/${value.month}/${value.year}';
    }

    return '-';
  }

  String _formatRupiah(dynamic value) {
    final number = value is num ? value : 0;
    final text = number.toInt().toString();
    final formatted = text.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
    return 'Rp$formatted';
  }

  Color _statusColor(String status) {
    if (status == 'Dikonfirmasi') return Colors.green;
    if (status == 'Ditolak') return Colors.red;
    if (status == 'Selesai') return Colors.blue;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: maroon,
        foregroundColor: Colors.white,
        title: const Text('Admin Griya Sasa'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('created_at', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Gagal mengambil data pesanan.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          if (documents.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada pesanan pelanggan.',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: const Color(0xFFF8EDEA),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.shopping_bag_outlined,
                        color: maroon,
                        size: 35,
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Pesanan'),
                          Text(
                            '${documents.length} pesanan',
                            style: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              color: maroon,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Daftar Pesanan Pelanggan',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              for (final document in documents)
                _buildOrderCard(
                  context,
                  document.id,
                  document.data(),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    String orderId,
    Map<String, dynamic> data,
  ) {
    final status = _value(data['status'], 'Menunggu Konfirmasi');
    final items = data['items'];

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.receipt_long, color: maroon),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pesanan ${_value(data['code'], orderId)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(),

            _detail('Nama Pemesan', data['customer_name']),
            _detail('Nomor HP', data['phone']),
            _detail('Tanggal Pesan', _formatDate(data['created_at'])),
            _detail('Tanggal Mulai Sewa', _formatDate(data['start_date'])),
            _detail('Alamat', data['address']),
            _detail('Identitas', data['id_type']),
            _detail('Nomor Identitas', data['id_number']),
            _detail('Pembayaran', data['payment_method']),
            _detail('Catatan', data['note']),

            const SizedBox(height: 12),
            const Text(
              'Detail Baju',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            if (items is List && items.isNotEmpty)
              ...items.map((item) {
                if (item is! Map) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '• ${_value(item['name'])} '
                    '| Ukuran ${_value(item['size'])} '
                    '| ${_value(item['days'])} hari',
                  ),
                );
              })
            else
              const Text('Detail baju tidak tersedia.'),

            const Divider(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Pembayaran',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  _formatRupiah(data['total']),
                  style: const TextStyle(
                    color: maroon,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                const Text(
                  'Status: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Expanded(
                  child: Text(
                    status,
                    style: TextStyle(
                      color: _statusColor(status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: [
                'Menunggu Konfirmasi',
                'Dikonfirmasi',
                'Ditolak',
                'Selesai',
              ].contains(status)
                  ? status
                  : 'Menunggu Konfirmasi',
              decoration: const InputDecoration(
                labelText: 'Ubah Status Pesanan',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Menunggu Konfirmasi',
                  child: Text('Menunggu Konfirmasi'),
                ),
                DropdownMenuItem(
                  value: 'Dikonfirmasi',
                  child: Text('Dikonfirmasi'),
                ),
                DropdownMenuItem(
                  value: 'Ditolak',
                  child: Text('Ditolak'),
                ),
                DropdownMenuItem(
                  value: 'Selesai',
                  child: Text('Selesai'),
                ),
              ],
              onChanged: (value) {
                if (value != null && value != status) {
                  _updateStatus(context, orderId, value);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _detail(String title, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(
              title,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(_value(value)),
          ),
        ],
      ),
    );
  }
}
