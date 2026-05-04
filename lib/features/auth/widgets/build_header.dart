import 'package:fellow4u/features/auth/widgets/header_clipper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

Widget buildHeader(BuildContext context) {
  return Stack(
    children: [
      ClipPath(
        clipper: HeaderClipper(),
        child: Container(height: 220, color: const Color(0xFF23D9A1)),
      ),

      Positioned(
        top: 60,
        left: 25,
        child: SvgPicture.asset('assets/svg/miniLogo.svg', width: 50),
      ),

      //Plane
      Positioned(
        top: 40,
        right: 20,
        child: SvgPicture.asset('assets/images/airplane.svg', width: 80),
      ),

      //cloud
      Positioned(
        top: 100,
        right: 80,
        child: SvgPicture.asset('assets/images/cloud.svg', width: 40),
      ),
    ],
  );
}
