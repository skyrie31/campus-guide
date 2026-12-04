import 'package:flutter/material.dart';

abstract final class DesignTokens {
  static const space4 = 4.0,
      space8 = 8.0,
      space12 = 12.0,
      space16 = 16.0,
      space24 = 24.0,
      space32 = 32.0,
      space48 = 48.0;
  static const radius = 12.0, smallRadius = 8.0;
  static const compact = 600.0, rail = 900.0, expanded = 1200.0;
  static const contentWidth = 1120.0, articleWidth = 720.0, formWidth = 420.0;
  static EdgeInsets pagePadding(BuildContext context) => EdgeInsets.symmetric(
    horizontal: MediaQuery.sizeOf(context).width < compact ? 20 : 32,
    vertical: 24,
  );
}
