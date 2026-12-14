import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'glass_tokens.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = GlassTokens.radius,
    this.opacity = 0.82,
    this.blur = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double opacity;
  final bool blur;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: GlassTokens.surface(opacity),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: GlassTokens.border(0.10),
        width: GlassTokens.borderWidth,
      ),
      boxShadow: const <BoxShadow>[
        BoxShadow(
          color: GlassTokens.shadow,
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    );

    Widget content = Container(
      decoration: decoration,
      padding: padding,
      child: child,
    );

    if (blur) {
      content = BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: GlassTokens.blurSigma,
          sigmaY: GlassTokens.blurSigma,
        ),
        child: content,
      );
    }

    content = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: content,
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}
