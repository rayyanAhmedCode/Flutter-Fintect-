import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final Color? color;
  final Border? border;
  final EdgeInsetsGeometry? padding;
  final double blur;

  const GlassCard({
    Key? key,
    required this.child,
    this.radius = 24.0,
    this.color,
    this.border,
    this.padding = const EdgeInsets.all(20.0),
    this.blur = 20.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: LuminousTheme.glassCardDecoration(
            radius: radius,
            color: color,
            border: border,
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
