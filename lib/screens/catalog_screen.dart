import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/product_card.dart';
import '../widgets/state_message.dart';
import 'product_detail_screen.dart';

/// Katalog baju dari REST API dengan 4 kondisi tampilan:
/// Loading, Success, Empty, dan Error (dengan tombol Coba Lagi).
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _api = ApiService();
  final _searchCtrl = TextEditingController();
  late Future<List<Product>> _future;
  String _category = 'Semua';

  @override
  void initState() {
    super.initState();
    _future = _api.fetchProducts();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _future = _api.fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: _future,
      builder: (context, snapshot) {
        // 1. LOADING
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        // 2. ERROR
        if (snapshot.hasError) {
          final err = snapshot.error;
          return StateMessage(
            icon: Icons.wifi_off_rounded,
            title: 'Gagal memuat katalog',
            message: err is ApiException
                ? err.message
                : 'Terjadi kesalahan tak terduga.',
            actionLabel: 'Coba Lagi',
            onAction: _reload,
          );
        }

        final all = snapshot.data ?? <Product>[];

        // 3. EMPTY (data dari API kosong)
        if (all.isEmpty) {
          return StateMessage(
            icon: Icons.inventory_2_outlined,
            title: 'Belum ada baju',
            message: 'Katalog masih kosong. Silakan cek lagi nanti.',
            actionLabel: 'Muat Ulang',
            onAction: _reload,
          );
        }

        // 4. SUCCESS
        final categories = ['Semua', ...all.map((p) => p.category).toSet()];
        final query = _searchCtrl.text.trim().toLowerCase();
        final filtered = all.where((p) {
          final okCategory = _category == 'Semua' || p.category == _category;
          final okQuery = query.isEmpty || p.name.toLowerCase().contains(query);
          return okCategory && okQuery;
        }).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Cari baju adat...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  suffixIcon: _searchCtrl.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                          },
                        ),
                ),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final c = categories[index];
                  return ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  );
                },
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? const StateMessage(
                      icon: Icons.search_off,
                      title: 'Tidak ditemukan',
                      message: 'Tidak ada baju yang cocok dengan pencarianmu.',
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 220,
                        childAspectRatio: 0.68,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final product = filtered[index];
                        return ProductCard(
                          product: product,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  ProductDetailScreen(product: product),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
