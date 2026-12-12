import 'package:flutter/material.dart';

/// Cuts a box so its top and bottom edges are soft waves,
/// like the light green background behind "منتجات تناسب ذوقك" in Figma.
/// Used with ClipPath: ClipPath(clipper: WaveClipper(), child: Container(...)).
class WaveClipper extends CustomClipper<Path> {
  /// How tall each wave is, in pixels.
  final double waveHeight;

  const WaveClipper({this.waveHeight = 24});

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();

    // Top edge: starts low on the left, goes up in the middle, ends low
    path.moveTo(0, waveHeight);
    path.quadraticBezierTo(w * 0.25, 0, w * 0.5, waveHeight * 0.6);
    path.quadraticBezierTo(w * 0.75, waveHeight * 1.2, w, 0);

    // Bottom edge: the same idea, drawn from right to left
    path.lineTo(w, h - waveHeight);
    path.quadraticBezierTo(w * 0.75, h, w * 0.5, h - waveHeight * 0.6);
    path.quadraticBezierTo(w * 0.25, h - waveHeight * 1.2, 0, h);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(WaveClipper oldClipper) =>
      oldClipper.waveHeight != waveHeight;
}
