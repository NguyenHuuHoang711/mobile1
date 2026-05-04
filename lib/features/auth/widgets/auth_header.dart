import 'package:flutter/material.dart';
import 'header_clipper.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipPath(
          clipper: HeaderClipper(),
          child: Container(height: 200, color: const Color(0xFF23D9A1)),
        ),
        // Logo Placeholder
        Positioned(
          top: 60,
          left: 25,
          child: Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                "b",
                style: TextStyle(
                  color: Color(0xFF23D9A1),
                  fontWeight: FontWeight.bold,
                  fontSize: 30,
                ),
              ),
            ),
          ),
        ),
        // Họa tiết máy bay/mây Placeholder
        Positioned(
          top: 40,
          right: 20,
          child: Container(
            width: 80,
            height: 60,
            color: Colors.white.withOpacity(0.1),
          ),
        ),
      ],
    );
  }
}
