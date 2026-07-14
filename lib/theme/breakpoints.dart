import 'package:flutter/material.dart';

/// Canonical layout breakpoints for the KCC ID dashboard.
///
/// - mobile  < 600  — phone (portrait/landscape narrow)
/// - tablet  600–899 — large phone / small tablet
/// - desktop ≥ 900  — permanent sidebar layouts
/// - wide    ≥ 1400 — max KPI columns
class Breakpoints {
  Breakpoints._();

  static const double mobile = 600;
  static const double tablet = 900;
  static const double desktop = 900;
  static const double wide = 1400;
}

enum ScreenSize { mobile, tablet, desktop, wide }

/// Spacing scale used across cards, shells, and screens.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Page padding that tightens on narrow viewports.
  static EdgeInsets pagePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < Breakpoints.mobile) {
      return const EdgeInsets.all(AppSpacing.lg);
    }
    if (width < Breakpoints.tablet) {
      return const EdgeInsets.all(AppSpacing.xl);
    }
    return const EdgeInsets.all(AppSpacing.xxl);
  }

  static double pageInset(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < Breakpoints.mobile) return AppSpacing.lg;
    if (width < Breakpoints.tablet) return AppSpacing.xl;
    return AppSpacing.xxl;
  }
}

extension ResponsiveContext on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);

  double get screenWidth => screenSize.width;

  double get screenHeight => screenSize.height;

  ScreenSize get layoutSize {
    final w = screenWidth;
    if (w < Breakpoints.mobile) return ScreenSize.mobile;
    if (w < Breakpoints.tablet) return ScreenSize.tablet;
    if (w < Breakpoints.wide) return ScreenSize.desktop;
    return ScreenSize.wide;
  }

  bool get isMobile => screenWidth < Breakpoints.mobile;

  bool get isTablet =>
      screenWidth >= Breakpoints.mobile && screenWidth < Breakpoints.tablet;

  bool get isDesktop => screenWidth >= Breakpoints.desktop;

  bool get isCompact => screenWidth < Breakpoints.tablet;

  /// Content-area width when permanent sidebar is visible.
  bool get useDrawerNav => screenWidth < Breakpoints.tablet;

  Orientation get orientation => MediaQuery.orientationOf(this);

  bool get isLandscape => orientation == Orientation.landscape;

  /// Safe dialog width that never exceeds the viewport.
  double dialogWidth({double preferred = 400}) {
    return (screenWidth - 48).clamp(280.0, preferred);
  }

  /// Adaptive page padding.
  EdgeInsets get pagePadding => AppSpacing.pagePadding(this);

  double get pageInset => AppSpacing.pageInset(this);

  /// Title scale for top bars and section headers.
  double get titleFontSize => isMobile ? 18.0 : 20.0;

  double get kpiValueFontSize {
    if (isMobile) return 26.0;
    if (isTablet) return 30.0;
    return 36.0;
  }

  double get kpiCardHeight {
    if (isMobile) return 168.0;
    if (isTablet) return 188.0;
    return 210.0;
  }

  double get chartHeight {
    if (isMobile) return 220.0;
    if (isTablet) return 260.0;
    return 300.0;
  }
}

/// Picks a value based on the current [ScreenSize].
T responsiveValue<T>(
  BuildContext context, {
  required T mobile,
  T? tablet,
  T? desktop,
  T? wide,
}) {
  switch (context.layoutSize) {
    case ScreenSize.mobile:
      return mobile;
    case ScreenSize.tablet:
      return tablet ?? mobile;
    case ScreenSize.desktop:
      return desktop ?? tablet ?? mobile;
    case ScreenSize.wide:
      return wide ?? desktop ?? tablet ?? mobile;
  }
}

/// Constrains dialog/sheet content to the available viewport.
Widget constrainedDialogBody({
  required BuildContext context,
  required Widget child,
  double preferredWidth = 400,
}) {
  return SizedBox(
    width: context.dialogWidth(preferred: preferredWidth),
    child: child,
  );
}
