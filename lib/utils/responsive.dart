import 'package:flutter/material.dart';

/// Simple breakpoints for phone / tablet / desktop web.
class Responsive {
  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= 600 && w < 1024;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 1024;

  /// Max content width on large screens so forms/feeds don't stretch.
  static double contentWidth(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= 1200) return 720;
    if (w >= 900) return 640;
    if (w >= 600) return 520;
    return w;
  }

  static EdgeInsets pagePadding(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= 900) return const EdgeInsets.symmetric(horizontal: 32, vertical: 16);
    if (w >= 600) return const EdgeInsets.symmetric(horizontal: 24, vertical: 12);
    return const EdgeInsets.all(12);
  }
}

/// Centers child and constrains max width — use for forms and feed lists on web.
class ResponsiveBody extends StatelessWidget {
  final Widget child;
  final double? maxWidth;

  const ResponsiveBody({super.key, required this.child, this.maxWidth});

  @override
  Widget build(BuildContext context) {
    final max = maxWidth ?? Responsive.contentWidth(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: max),
        child: child,
      ),
    );
  }
}