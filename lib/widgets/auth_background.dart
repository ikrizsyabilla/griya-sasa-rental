import 'package:flutter/material.dart';

/// Latar bermotif untuk layar Login/Register: header maroon melengkung
/// dengan pola belah ketupat emas, di atas dasar krem.
class AuthBackground extends StatelessWidget {
  final Widget child;
  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: const Color(0xFFFDFAEE)),
        ClipPath(
          clipper: _CurveClipper(),
          child: Container(
            height: 300,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF5E1F1A), Color(0xFF7B2D26), Color(0xFFA24A3B)],
              ),
            ),
            child: CustomPaint(painter: _DiamondPatternPainter()),
          ),
        ),
        child,
      ],
    );
  }
}

class _CurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - 40);
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 30,
      size.width,
      size.height - 40,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _DiamondPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color.fromRGBO(224, 183, 76, 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const step = 36.0;
    for (double y = 0; y < size.height; y += step) {
      for (double x = 0; x < size.width; x += step) {
        final cx = x + step / 2;
        final cy = y + step / 2;
        final path = Path()
          ..moveTo(cx, cy - step / 2)
          ..lineTo(cx + step / 2, cy)
          ..lineTo(cx, cy + step / 2)
          ..lineTo(cx - step / 2, cy)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}