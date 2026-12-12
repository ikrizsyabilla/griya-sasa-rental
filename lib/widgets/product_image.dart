import 'package:flutter/material.dart';

/// Gambar produk dari URL. Mengisi ruang yang tersedia.
/// Jika URL kosong atau gagal dimuat, tampil ikon pengganti.
class ProductImage extends StatelessWidget {
  final String url;

  const ProductImage({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFF3E6D3);
    const placeholder = ColoredBox(
      color: bg,
      child: Center(
        child: Icon(Icons.checkroom, size: 48, color: Color(0xFFB08D57)),
      ),
    );

    if (url.isEmpty) return placeholder;

    return Image.network(
      url,
      width: double.infinity,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const ColoredBox(
          color: bg,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }
}
