import 'package:flutter/material.dart';

import '../models/order.dart';
import '../utils/formatters.dart';

/// Bukti pemesanan setelah checkout, juga dipakai sebagai detail transaksi
/// saat dibuka dari halaman Riwayat (fromHistory = true).
class OrderSuccessScreen extends StatelessWidget {
  final Order order;
  final bool fromHistory;

  const OrderSuccessScreen({
    super.key,
    required this.order,
    this.fromHistory = false,
  });

  /// Menyamarkan nomor identitas: hanya 4 digit terakhir yang terlihat.
  String _maskedId(String id) {
    if (id.length <= 4) return id;
    return '${'*' * (id.length - 4)}${id.substring(id.length - 4)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(fromHistory ? 'Detail Transaksi' : 'Bukti Pemesanan'),
        automaticallyImplyLeading: fromHistory,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (!fromHistory) ...[
                Icon(Icons.check_circle, size: 80, color: Colors.green[700]),
                const SizedBox(height: 12),
                Text(
                  'Pesanan berhasil dibuat!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
              ],
              const Text('Kode transaksi', textAlign: TextAlign.center),
              SelectableText(
                order.code,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF7B2D26),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _InfoRow('Tanggal pesan', formatDateTime(order.createdAt)),
                      _InfoRow('Nama pemesan', order.customerName),
                      _InfoRow('Nomor HP', order.phone),
                      _InfoRow('Mulai sewa', formatDate(order.startDate)),
                      _InfoRow('Alamat', order.address),
                      _InfoRow(
                        'Jaminan',
                        '${order.idType} (${_maskedId(order.idNumber)})',
                      ),
                      _InfoRow('Pembayaran', order.paymentMethod),
                      if (order.note.isNotEmpty) _InfoRow('Catatan', order.note),
                      _InfoRow('Status', order.status),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      for (final item in order.items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.name}\n'
                                  'Ukuran ${item.size} - ${item.days} hari x '
                                  '${formatRupiah(item.pricePerDay)}',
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
                              'Total bayar',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Text(
                            formatRupiah(order.total),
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
              if (!fromHistory) ...[
                const SizedBox(height: 12),
                const Text(
                  'Admin Griya Sasa akan menghubungi Anda melalui WhatsApp '
                  'untuk konfirmasi pesanan dan pembayaran.',
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: fromHistory
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                  child: const Text('Kembali ke Beranda'),
                ),
              ),
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
