import 'package:flutter/material.dart';

class Responsive {
  static double width(BuildContext context) =>
      MediaQuery.of(context).size.width;
  static double height(BuildContext context) =>
      MediaQuery.of(context).size.height;
  static bool isSmall(BuildContext context) => width(context) < 360;
  static bool isMedium(BuildContext context) =>
      width(context) >= 360 && width(context) < 600;
  static bool isTablet(BuildContext context) =>
      width(context) >= 600 && width(context) < 1100;
  static bool isDesktop(BuildContext context) => width(context) >= 1100;
  static double font(BuildContext context, double size) {
    if (isSmall(context)) return size * 0.85;
    if (isTablet(context)) return size * 1.2;
    if (isDesktop(context)) return size * 1.4;
    return size;
  }

  static EdgeInsets padding(BuildContext context) {
    if (isSmall(context)) return const EdgeInsets.all(12);
    if (isTablet(context)) {
      return const EdgeInsets.symmetric(horizontal: 80, vertical: 20);
    }
    if (isDesktop(context)) {
      return const EdgeInsets.symmetric(horizontal: 200, vertical: 30);
    }
    return const EdgeInsets.all(24);
  }
}
