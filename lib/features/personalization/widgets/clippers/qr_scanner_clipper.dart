import 'package:flutter/widgets.dart';

class QRScannerClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    double cutoutSize = 250.0;
    double cornerRadius = 24.0;
    double left = (size.width - cutoutSize) / 2;
    double top = (size.height - cutoutSize) / 2;

    Path path = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left, top, cutoutSize, cutoutSize), Radius.circular(cornerRadius)));

    return Path.combine(PathOperation.difference, Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)), path);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
