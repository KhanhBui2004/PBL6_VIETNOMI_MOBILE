import 'package:flutter/material.dart';

class CustomDiamond extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.moveTo(size.width * 0.1000000, size.height * 0.4400000);
    path.quadraticBezierTo(
      size.width * 0.0243800,
      size.height * 0.5247000,
      size.width * 0.1000000,
      size.height * 0.6000000,
    );
    path.quadraticBezierTo(
      size.width * 0.3550000,
      size.height * 0.8250000,
      size.width * 0.4400000,
      size.height * 0.9000000,
    );
    path.quadraticBezierTo(
      size.width * 0.5140600,
      size.height * 0.9574800,
      size.width * 0.5800000,
      size.height * 0.9000000,
    );
    path.quadraticBezierTo(
      size.width * 0.8200000,
      size.height * 0.6450000,
      size.width * 0.9000000,
      size.height * 0.5600000,
    );
    path.quadraticBezierTo(
      size.width * 0.9500400,
      size.height * 0.5009400,
      size.width * 0.9000000,
      size.height * 0.4200000,
    );
    path.quadraticBezierTo(
      size.width * 0.6450000,
      size.height * 0.1800000,
      size.width * 0.5600000,
      size.height * 0.1000000,
    );
    path.quadraticBezierTo(
      size.width * 0.5029400,
      size.height * 0.0446800,
      size.width * 0.4200000,
      size.height * 0.1000000,
    );
    path.quadraticBezierTo(
      size.width * 0.3400000,
      size.height * 0.1850000,
      size.width * 0.1000000,
      size.height * 0.4400000,
    );
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return true;
  }
}
