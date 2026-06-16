import 'package:flutter/widgets.dart';

// Screen-size helpers.
extension Responsive on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  bool get isTablet => screenWidth >= 600; // tablet
  bool get isWide => screenWidth >= 840; // big tablet, fits two columns
}
