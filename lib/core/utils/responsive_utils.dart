import 'package:material_ui/material_ui.dart';

class ResponsiveUtils {
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;

  static const double tabletMaxContentWidth = 840;
  static const double desktopMaxContentWidth = 1200;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= mobileBreakpoint &&
      MediaQuery.sizeOf(context).width < tabletBreakpoint;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tabletBreakpoint;

  static double getResponsivePadding(BuildContext context) {
    if (isMobile(context)) return 10;
    if (isTablet(context)) return 16;
    return 24;
  }

  static double getResponsiveCardMargin(BuildContext context) {
    if (isMobile(context)) return 10;
    if (isTablet(context)) return 12;
    return 16;
  }

  static double getResponsiveFontSize(
    BuildContext context,
    double baseFontSize,
  ) {
    if (isMobile(context)) return baseFontSize;
    if (isTablet(context)) return baseFontSize * 1.1;
    return baseFontSize * 1.2;
  }

  static int getGridCrossAxisCount(BuildContext context) {
    if (isMobile(context)) return 1;
    if (isTablet(context)) return 2;
    return 3;
  }

  static double getMaxContentWidth(BuildContext context) {
    if (isDesktop(context)) return desktopMaxContentWidth;
    if (isTablet(context)) return tabletMaxContentWidth;
    return double.infinity;
  }

  static bool preferCompactNow(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return MediaQuery.orientationOf(context) == Orientation.landscape ||
        size.height < 560;
  }

  static bool preferLandscapeSplit(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width >= mobileBreakpoint && size.width > size.height;
  }

  static bool preferGeolocationSidebar(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= mobileBreakpoint;

  static bool preferWeatherSplit(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= mobileBreakpoint;

  static bool preferNavigationRail(BuildContext context) =>
      preferWeatherSplit(context);

  static const double navigationRailWidth = 88;

  static int weatherDailyPreviewCount(BuildContext context) => 7;

  static double getWeatherPagePadding(BuildContext context) {
    if (isMobile(context) || isTablet(context)) return 16;
    return 24;
  }

  static double? getWeatherContentMaxWidth(BuildContext context) {
    if (isDesktop(context) || preferLandscapeSplit(context)) {
      return desktopMaxContentWidth;
    }
    return null;
  }

  static int weatherVariablesCrossAxisCount(double maxWidth) {
    if (maxWidth < 420) return 3;
    if (maxWidth < 600) return 4;
    if (maxWidth < 900) return 6;
    return 8;
  }

  static double getFormMaxWidth(BuildContext context) {
    if (preferLandscapeSplit(context)) return tabletMaxContentWidth;
    if (isMobile(context)) return double.infinity;
    return 520;
  }

  static double getOnboardingMaxWidth(BuildContext context) =>
      getFormMaxWidth(context);
}

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= ResponsiveUtils.tabletBreakpoint) {
          return desktop ?? tablet ?? mobile;
        } else if (constraints.maxWidth >= ResponsiveUtils.mobileBreakpoint) {
          return tablet ?? mobile;
        } else {
          return mobile;
        }
      },
    );
  }
}

class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child, this.maxWidth});

  final Widget child;

  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final effectiveMax =
        maxWidth ?? ResponsiveUtils.getMaxContentWidth(context);

    if (effectiveMax == double.infinity) {
      return child;
    }

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: effectiveMax),
        child: child,
      ),
    );
  }
}
