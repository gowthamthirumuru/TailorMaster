import 'package:flutter/widgets.dart';

/// Responsive width breakpoints defined in DESIGN_PLAN.md.
enum ScreenSizeClass {
  /// Standard phones in portrait (`< 600dp`).
  compact,

  /// Foldables, large phablets, small tablets (`600–839dp`).
  medium,

  /// 10"–11" tablets (`840–1199dp`) — enables NavigationRail & split-pane Studio.
  expanded,

  /// 13" tablets & desktop cutting stations (`>= 1200dp`).
  large;

  bool get usesRail => this == expanded || this == large;
  bool get usesSplitPane => this == expanded || this == large;
}

ScreenSizeClass screenSizeClassForWidth(double width) {
  if (width < 600) return ScreenSizeClass.compact;
  if (width < 840) return ScreenSizeClass.medium;
  if (width < 1200) return ScreenSizeClass.expanded;
  return ScreenSizeClass.large;
}

extension ResponsiveContext on BuildContext {
  ScreenSizeClass get sizeClass =>
      screenSizeClassForWidth(MediaQuery.sizeOf(this).width);

  double get horizontalPadding => sizeClass.usesSplitPane ? 24.0 : 16.0;
}
