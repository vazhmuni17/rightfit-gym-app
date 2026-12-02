import 'package:flutter/material.dart';

class ResponsiveShell extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  const ResponsiveShell({super.key, required this.mobile, this.tablet, this.desktop});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth >= 1024) return desktop ?? tablet ?? mobile;
      if (constraints.maxWidth >= 600) return tablet ?? mobile;
      return mobile;
    });
  }
}
