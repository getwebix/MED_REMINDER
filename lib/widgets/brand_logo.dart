import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BrandLogo extends StatelessWidget {
  final double size;

  /// Corner radius. The picture has a pale background of its own, so on a
  /// coloured surface it reads as a tile when the corners are rounded.
  final double radius;

  const BrandLogo({super.key, this.size = 150, this.radius = 0});

  @override
  Widget build(BuildContext context) {
    final logo = SvgPicture.asset(
      'assets/images/med_remind_logo.svg',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
    if (radius <= 0) return logo;
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: logo);
  }
}
