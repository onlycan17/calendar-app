import 'dart:ui';
import 'package:flutter/material.dart';

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    this.borderRadius = 20.0,
    this.blurSigma = 14.0,
    this.backgroundColor,
    this.borderColor,
    this.glowColor,
    this.hasGlow = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blurSigma;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? glowColor;
  final bool hasGlow;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(borderRadius);
    final Color effectiveBgColor =
        backgroundColor ?? const Color(0xFF0C1214).withValues(alpha: 0.48);
    final Color effectiveBorder =
        borderColor ?? Colors.white.withValues(alpha: 0.16);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: effectiveBgColor,
            borderRadius: radius,
            border: Border.all(color: effectiveBorder, width: 1.0),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
              if (hasGlow && glowColor != null)
                BoxShadow(
                  color: glowColor!.withValues(alpha: 0.3),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
