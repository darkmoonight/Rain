import 'package:material_ui/material_ui.dart';

/// Breakpoint helpers and responsive sizing for adaptive layouts.
class ResponsiveUtils {
  // Breakpoints

  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;

  /// Max content width on tablet / phone landscape.
  static const double tabletMaxContentWidth = 840;

  /// Max content width on desktop-sized windows.
  static const double desktopMaxContentWidth = 1200;

  /// Whether the current width is below the mobile breakpoint.
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobileBreakpoint;

  /// Whether the current width falls within the tablet range.
  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= mobileBreakpoint &&
      MediaQuery.of(context).size.width < tabletBreakpoint;

  /// Whether the current width is at or above the tablet breakpoint (desktop layouts).
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= tabletBreakpoint;

  /// Returns screen-edge padding scaled to the current form factor.
  static double getResponsivePadding(BuildContext context) {
    if (isMobile(context)) return 10;
    if (isTablet(context)) return 16;
    return 24;
  }

  /// Returns card margin scaled to the current form factor.
  static double getResponsiveCardMargin(BuildContext context) {
    if (isMobile(context)) return 10;
    if (isTablet(context)) return 12;
    return 16;
  }

  /// Scales [baseFontSize] up on larger screens.
  static double getResponsiveFontSize(
    BuildContext context,
    double baseFontSize,
  ) {
    if (isMobile(context)) return baseFontSize;
    if (isTablet(context)) return baseFontSize * 1.1;
    return baseFontSize * 1.2;
  }

  /// Returns a grid column count suited to the current width.
  static int getGridCrossAxisCount(BuildContext context) {
    if (isMobile(context)) return 1;
    if (isTablet(context)) return 2;
    return 3;
  }

  /// Caps content width on tablet/desktop; unbounded on narrow phones.
  static double getMaxContentWidth(BuildContext context) {
    if (isDesktop(context)) return desktopMaxContentWidth;
    if (isTablet(context)) return tabletMaxContentWidth;
    return double.infinity;
  }

  /// Prefer compact weather header when the viewport is short or landscape.
  static bool preferCompactNow(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return MediaQuery.orientationOf(context) == Orientation.landscape ||
        size.height < 560;
  }

  /// Side-by-side content when the viewport is wide and short (tablet landscape).
  static bool preferLandscapeSplit(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width >= mobileBreakpoint && size.width > size.height;
  }

  /// Left docked geolocation form chrome on tablet+.
  static bool preferGeolocationSidebar(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= mobileBreakpoint;

  /// Fixed width for the geolocation form sidebar on tablet+.
  static const double geolocationSidebarWidth = 360;

  /// Two-column weather layout and side navigation rail on tablet+.
  static bool preferWeatherSplit(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= mobileBreakpoint;

  /// Side navigation rail instead of bottom bar on tablet+.
  static bool preferNavigationRail(BuildContext context) =>
      preferWeatherSplit(context);

  /// Fixed width for the shell [NavigationRail] on tablet+.
  static const double navigationRailWidth = 88;

  /// Daily forecast preview rows: fewer on phone, a week on tablet+.
  static int weatherDailyPreviewCount(BuildContext context) =>
      isMobile(context) ? 5 : 7;

  /// Horizontal page padding for weather detail screens.
  static double getWeatherPagePadding(BuildContext context) {
    if (isMobile(context) || isTablet(context)) return 16;
    return 24;
  }

  /// Optional max width for weather detail shells; null uses [getMaxContentWidth].
  static double? getWeatherContentMaxWidth(BuildContext context) {
    if (isDesktop(context) || preferLandscapeSplit(context)) {
      return desktopMaxContentWidth;
    }
    return null;
  }

  /// Hourly variables grid columns for the given content width.
  static int weatherVariablesCrossAxisCount(double maxWidth) {
    if (maxWidth < 420) return 3;
    if (maxWidth < 600) return 4;
    if (maxWidth < 900) return 6;
    return 8;
  }

  /// Caps form / onboarding column width; wider when split for side-by-side panes.
  static double getFormMaxWidth(BuildContext context) {
    if (preferLandscapeSplit(context)) return tabletMaxContentWidth;
    if (isMobile(context)) return double.infinity;
    return 520;
  }

  /// Caps onboarding column width (alias of [getFormMaxWidth]).
  static double getOnboardingMaxWidth(BuildContext context) =>
      getFormMaxWidth(context);

  /// Returns uniform edge insets based on responsive padding.
  static EdgeInsets getResponsiveEdgeInsets(BuildContext context) {
    final padding = getResponsivePadding(context);
    return EdgeInsets.all(padding);
  }

  /// Returns the circular slider diameter for the current form factor.
  static double getCircularSliderSize(BuildContext context) {
    if (isMobile(context)) return 70;
    if (isTablet(context)) return 90;
    return 110;
  }

  /// Returns a smaller circular control diameter for compact layouts.
  static double getTaskCardCircularSliderSize(BuildContext context) {
    if (isMobile(context)) return 60;
    if (isTablet(context)) return 70;
    return 80;
  }
}

/// Picks among mobile, tablet, and desktop child widgets by width.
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

  /// Builds the layout variant matching the current screen width.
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

/// Centers [child] and constrains width on tablet/desktop screens.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child, this.maxWidth});

  final Widget child;

  /// Optional cap; defaults to [ResponsiveUtils.getMaxContentWidth].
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
