import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTokens {
  static const scaffold = Color(0xFF0D0D0F);
  static const sheet = Color(0xFF111114);
  static const glassBorder = Color(0x1AFFFFFF);
  static const accent = Color(0xFF7B4FFF);
  static const accentLight = Color(0xFF9B6FFF);
  static const muted = Color(0xFFB39DDB);

  static const accentGradient = LinearGradient(
    colors: [accent, accentLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static TextStyle title({double size = 20}) => GoogleFonts.poppins(
    fontSize: size,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static TextStyle body({double size = 14, Color color = Colors.white}) =>
      GoogleFonts.sora(fontSize: size, color: color);

  static TextStyle poppins({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = Colors.white,
  }) => GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);
}

BoxDecoration glassDecoration({double radius = 16}) {
  return BoxDecoration(
    color: Colors.white.withOpacity(0.04),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: Colors.white.withOpacity(0.1)),
  );
}

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.radius = 16,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding,
          decoration: glassDecoration(radius: radius),
          child: child,
        ),
      ),
    );
  }
}
