import 'package:flutter/widgets.dart';

/// Breakpoints for responsive layout decisions
class AppBreakpoints {
  AppBreakpoints._();

  static const double phone = 0;
  static const double tablet = 600;
  static const double largeTablet = 900;
  static const double desktop = 1200;
}

/// Device type based on screen width
enum DeviceType { phone, tablet, largeTablet, desktop }

/// Responsive utility for layout decisions.
/// Usage: `ResponsiveUtil.of(context).isPhone`
class ResponsiveUtil {
  const ResponsiveUtil._({required this.screenWidth, required this.screenHeight});

  final double screenWidth;
  final double screenHeight;

  factory ResponsiveUtil.of(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return ResponsiveUtil._(screenWidth: size.width, screenHeight: size.height);
  }

  DeviceType get deviceType {
    if (screenWidth >= AppBreakpoints.desktop) return DeviceType.desktop;
    if (screenWidth >= AppBreakpoints.largeTablet) return DeviceType.largeTablet;
    if (screenWidth >= AppBreakpoints.tablet) return DeviceType.tablet;
    return DeviceType.phone;
  }

  bool get isPhone => deviceType == DeviceType.phone;
  bool get isTablet => deviceType == DeviceType.tablet || deviceType == DeviceType.largeTablet;
  bool get isLargeTablet => deviceType == DeviceType.largeTablet;
  bool get isDesktop => deviceType == DeviceType.desktop;

  /// Responsive value — returns a different value based on screen size
  T responsive<T>({
    required T phone,
    T? tablet,
    T? largeTablet,
    T? desktop,
  }) {
    return switch (deviceType) {
      DeviceType.desktop => desktop ?? largeTablet ?? tablet ?? phone,
      DeviceType.largeTablet => largeTablet ?? tablet ?? phone,
      DeviceType.tablet => tablet ?? phone,
      DeviceType.phone => phone,
    };
  }

  /// Fractional width helper
  double widthFraction(double fraction) => screenWidth * fraction;

  /// Fractional height helper
  double heightFraction(double fraction) => screenHeight * fraction;

  /// Columns for grid layouts
  int get gridColumns => responsive(phone: 2, tablet: 3, largeTablet: 4, desktop: 5);

  /// Content max width for centered layouts
  double get contentMaxWidth => responsive(
        phone: double.infinity,
        tablet: 600,
        largeTablet: 800,
        desktop: 1000,
      );

  /// Horizontal padding for page-level content
  double get horizontalPagePadding => responsive(
        phone: 16.0,
        tablet: 24.0,
        largeTablet: 32.0,
        desktop: 40.0,
      );
}

/// Widget that rebuilds when device type changes
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    super.key,
    required this.phone,
    this.tablet,
    this.largeTablet,
  });

  final Widget Function(BuildContext context, ResponsiveUtil responsive) phone;
  final Widget Function(BuildContext context, ResponsiveUtil responsive)? tablet;
  final Widget Function(BuildContext context, ResponsiveUtil responsive)? largeTablet;

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveUtil.of(context);
    if (responsive.isLargeTablet && largeTablet != null) {
      return largeTablet!(context, responsive);
    }
    if (responsive.isTablet && tablet != null) {
      return tablet!(context, responsive);
    }
    return phone(context, responsive);
  }
}
