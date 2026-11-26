import 'package:flutter/widgets.dart';

/// Standardized screen categories used across all responsive UI screens.
enum DeviceScreenType { mobile, tablet, desktop }

/// Breakpoint definitions and helper methods for adaptive layouts.
///
/// Breakpoints:
/// - Mobile: `width < 600`
/// - Tablet: `600 <= width < 1024`
/// - Desktop: `width >= 1024`
class Responsive {
  Responsive._();

  static const double mobileBreakpoint = 600;
  static const double desktopBreakpoint = 1024;

  static bool isMobileWidth(double width) => width < mobileBreakpoint;

  static bool isTabletWidth(double width) =>
      width >= mobileBreakpoint && width < desktopBreakpoint;

  static bool isDesktopWidth(double width) => width >= desktopBreakpoint;

  static DeviceScreenType screenTypeForWidth(double width) {
    if (isDesktopWidth(width)) return DeviceScreenType.desktop;
    if (isTabletWidth(width)) return DeviceScreenType.tablet;
    return DeviceScreenType.mobile;
  }

  static bool isMobile(BuildContext context) =>
      isMobileWidth(MediaQuery.sizeOf(context).width);

  static bool isTablet(BuildContext context) =>
      isTabletWidth(MediaQuery.sizeOf(context).width);

  static bool isDesktop(BuildContext context) =>
      isDesktopWidth(MediaQuery.sizeOf(context).width);

  static DeviceScreenType screenType(BuildContext context) =>
      screenTypeForWidth(MediaQuery.sizeOf(context).width);
}

/// Adaptive widget that builds distinct layouts for mobile, tablet, and
/// desktop widths using [LayoutBuilder].
///
/// If [desktop] is omitted, it falls back to [tablet], then [mobile].
/// If [tablet] is omitted, it falls back to [mobile].
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (Responsive.isDesktopWidth(width)) {
          return (desktop ?? tablet ?? mobile)(context);
        }
        if (Responsive.isTabletWidth(width)) {
          return (tablet ?? mobile)(context);
        }
        return mobile(context);
      },
    );
  }
}
