import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../utils/formatters.dart';
import '../widgets/cart_button.dart';
import '../widgets/product_image.dart';
import 'cart_screen.dart';

/// Halaman detail baju: gambar, harga, stok, pilihan ukuran, deskripsi,
/// dan tombol Tambah ke Keranjang.
class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late String _size;

  @override
  void initState() {
    super.initState();
    _size = widget.product.sizes.isNotEmpty ? widget.product.sizes.first : '-';
  }

  void _addToCart() {
    final product = widget.product;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    context.read<CartProvider>().add(product, _size);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${product.name} (ukuran $_size) masuk keranjang.'),
        action: SnackBarAction(
          label: 'LIHAT',
          onPressed: () => navigator.push(
            MaterialPageRoute(builder: (_) => const CartScreen()),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const maroon = Color(0xFF7B2D26);
    final product = widget.product;
    final soldOut = product.stock <= 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        actions: const [CartButton()],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 480),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: ProductImage(url: product.imageUrl),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3E6D3),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          product.category,
                          style: const TextStyle(
                            color: Color(0xFF8A6A2F),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        product.name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${formatRupiah(product.pricePerDay)} / hari',
                        style: const TextStyle(
                          color: maroon,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            soldOut ? Icons.block : Icons.inventory_2_outlined,
                            size: 18,
                            color: soldOut ? Colors.red : Colors.green[700],
                          ),
                          const SizedBox(width: 6),
                          Text(
                            soldOut
                                ? 'Stok habis'
                                : 'Stok tersedia: ${product.stock}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Pilih ukuran',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final size in product.sizes)
                            ChoiceChip(
                              label: Text(size),
                              selected: _size == size,
                              onSelected: (_) => setState(() => _size = size),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Deskripsi',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(product.description),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: soldOut ? null : _addToCart,
            icon: const Icon(Icons.add_shopping_cart),
            label: Text(soldOut ? 'Stok Habis' : 'Tambah ke Keranjang'),
          ),
        ),
      ),
    );
  }
}
