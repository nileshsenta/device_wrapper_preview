import 'package:flutter/material.dart';
import 'device_mode.dart';

/// Configuration class for device dimensions and styling
class DeviceConfig {
  /// Width of the device frame (logical pixels / device points)
  final double width;

  /// Height of the device frame (logical pixels / device points)
  final double height;

  /// Device pixel ratio (scale factor for content)
  /// iPhone uses 3.0, iPad uses 2.0
  final double devicePixelRatio;

  /// Border radius for the device frame
  final double borderRadius;

  /// Border width for the device frame
  final double borderWidth;

  /// Border color for the device frame
  final Color borderColor;

  /// Background color behind the device frame
  final Color backgroundColor;

  /// Shadow configuration for the device frame
  final List<BoxShadow> shadows;

  /// Whether to show the device notch (for mobile)
  final bool showNotch;

  /// Whether to show the home indicator
  final bool showHomeIndicator;

  /// Whether this is a Samsung device (for different notch style)
  final bool isSamsung;

  /// Whether this is a desktop/laptop device
  final bool isDesktop;

  /// Whether this is a watch device
  final bool isWatch;

  const DeviceConfig({
    required this.width,
    required this.height,
    this.devicePixelRatio = 3.0,
    this.borderRadius = 55.0,
    this.borderWidth = 5.0,
    this.borderColor = const Color(0xFF1C1C1E),
    this.backgroundColor = const Color(0xFF000000),
    this.shadows = const [
      BoxShadow(
        color: Color(0x50000000),
        blurRadius: 40,
        spreadRadius: 2,
        offset: Offset(0, 20),
      ),
      BoxShadow(
        color: Color(0x15000000),
        blurRadius: 80,
        spreadRadius: 5,
        offset: Offset(0, 40),
      ),
    ],
    this.showNotch = true,
    this.showHomeIndicator = true,
    this.isSamsung = false,
    this.isDesktop = false,
    this.isWatch = false,
  });

  /// iPhone 17 Pro Max configuration (6.9" - 1320 x 2868 @ 3x)
  static const DeviceConfig iphone17ProMax = DeviceConfig(
    width: 440,
    height: 956,
    devicePixelRatio: 3.0,
    borderRadius: 58.0,
    borderWidth: 11.0,
    showNotch: true,
    showHomeIndicator: true,
    isSamsung: false,
  );

  /// iPhone 17 Pro configuration (6.3" - 1206 x 2622 @ 3x)
  static const DeviceConfig iphone17Pro = DeviceConfig(
    width: 402,
    height: 874,
    devicePixelRatio: 3.0,
    borderRadius: 56.0,
    borderWidth: 11.0,
    showNotch: true,
    showHomeIndicator: true,
    isSamsung: false,
  );

  /// iPhone 17 configuration (6.3" - 1206 x 2622 @ 3x)
  static const DeviceConfig iphone17 = DeviceConfig(
    width: 402,
    height: 874,
    devicePixelRatio: 3.0,
    borderRadius: 55.0,
    borderWidth: 12.0,
    showNotch: true,
    showHomeIndicator: true,
    isSamsung: false,
  );

  /// iPhone 16 Pro Max configuration (6.9" - 1320 x 2868 @ 3x)
  static const DeviceConfig iphone16ProMax = DeviceConfig(
    width: 440,
    height: 956,
    devicePixelRatio: 3.0,
    borderRadius: 58.0,
    borderWidth: 11.0,
    showNotch: true,
    showHomeIndicator: true,
    isSamsung: false,
  );

  /// iPhone 16 Pro configuration (6.3" - 1206 x 2622 @ 3x)
  static const DeviceConfig iphone16Pro = DeviceConfig(
    width: 402,
    height: 874,
    devicePixelRatio: 3.0,
    borderRadius: 56.0,
    borderWidth: 11.0,
    showNotch: true,
    showHomeIndicator: true,
    isSamsung: false,
  );

  /// iPhone 16 Plus configuration (6.7" - 1290 x 2796 @ 3x)
  static const DeviceConfig iphone16Plus = DeviceConfig(
    width: 430,
    height: 932,
    devicePixelRatio: 3.0,
    borderRadius: 55.0,
    borderWidth: 12.0,
    showNotch: true,
    showHomeIndicator: true,
    isSamsung: false,
  );

  /// iPhone 16 configuration (6.1" - 1179 x 2556 @ 3x)
  static const DeviceConfig iphone16 = DeviceConfig(
    width: 393,
    height: 852,
    devicePixelRatio: 3.0,
    borderRadius: 55.0,
    borderWidth: 12.0,
    showNotch: true,
    showHomeIndicator: true,
    isSamsung: false,
  );

  /// iPhone 16 Pro configuration (legacy alias)
  /// Physical resolution: 1179 x 2556 pixels @ 3x scale
  /// Logical resolution (device points): 393 x 852
  /// Aspect ratio: ~1:2.17 (9:19.5 Dynamic Island)
  static const DeviceConfig iphone = DeviceConfig(
    width: 393,
    height: 852,
    devicePixelRatio: 3.0,
    borderRadius: 55.0,
    borderWidth: 12.0,
    showNotch: true,
    showHomeIndicator: true,
    isSamsung: false,
  );

  /// Samsung Galaxy S26 Ultra configuration (6.9")
  static const DeviceConfig galaxyS26Ultra = DeviceConfig(
    width: 412,
    height: 915,
    devicePixelRatio: 3.5,
    borderRadius: 28.0,
    borderWidth: 9.0,
    showNotch: true,
    showHomeIndicator: false,
    isSamsung: true,
  );

  /// Samsung Galaxy S26+ configuration (6.7")
  static const DeviceConfig galaxyS26Plus = DeviceConfig(
    width: 412,
    height: 892,
    devicePixelRatio: 3.5,
    borderRadius: 45.0,
    borderWidth: 9.0,
    showNotch: true,
    showHomeIndicator: false,
    isSamsung: true,
  );

  /// Samsung Galaxy S26 configuration (6.2")
  static const DeviceConfig galaxyS26 = DeviceConfig(
    width: 384,
    height: 832,
    devicePixelRatio: 2.8125,
    borderRadius: 45.0,
    borderWidth: 9.0,
    showNotch: true,
    showHomeIndicator: false,
    isSamsung: true,
  );

  /// Samsung Galaxy S25 Ultra configuration (6.9")
  static const DeviceConfig galaxyS25Ultra = DeviceConfig(
    width: 412,
    height: 915,
    devicePixelRatio: 3.5,
    borderRadius: 26.0,
    borderWidth: 10.0,
    showNotch: true,
    showHomeIndicator: false,
    isSamsung: true,
  );

  /// Samsung Galaxy S25 configuration
  /// Physical resolution: 1080 x 2340 pixels @ 2.8125x scale
  /// Logical resolution (device points): ~384 x 832
  /// Aspect ratio: ~1:2.17 (19.5:9)
  static const DeviceConfig samsungPhone = DeviceConfig(
    width: 384,
    height: 832,
    devicePixelRatio: 2.8125,
    borderRadius: 45.0,
    borderWidth: 10.0,
    showNotch: true,
    showHomeIndicator: false,
    isSamsung: true,
  );

  /// Google Pixel 10 Pro XL configuration (6.8")
  static const DeviceConfig pixel10ProXL = DeviceConfig(
    width: 448,
    height: 998,
    devicePixelRatio: 3.0,
    borderRadius: 46.0,
    borderWidth: 10.0,
    showNotch: true,
    showHomeIndicator: true,
    isSamsung: true,
  );

  /// Google Pixel 10 Pro configuration (6.3")
  static const DeviceConfig pixel10Pro = DeviceConfig(
    width: 412,
    height: 915,
    devicePixelRatio: 3.0,
    borderRadius: 44.0,
    borderWidth: 10.0,
    showNotch: true,
    showHomeIndicator: true,
    isSamsung: true,
  );

  /// Google Pixel 10 configuration (6.3")
  static const DeviceConfig pixel10 = DeviceConfig(
    width: 412,
    height: 915,
    devicePixelRatio: 2.625,
    borderRadius: 44.0,
    borderWidth: 11.0,
    showNotch: true,
    showHomeIndicator: true,
    isSamsung: true,
  );

  /// Google Pixel 9a configuration (6.3")
  static const DeviceConfig pixel9a = DeviceConfig(
    width: 412,
    height: 915,
    devicePixelRatio: 2.625,
    borderRadius: 40.0,
    borderWidth: 13.0,
    showNotch: true,
    showHomeIndicator: true,
    isSamsung: true,
  );

  /// Samsung Galaxy Z Fold 6 (Unfolded) configuration (7.6")
  static const DeviceConfig galaxyZFold6 = DeviceConfig(
    width: 716,
    height: 844,
    devicePixelRatio: 3.0,
    borderRadius: 24.0,
    borderWidth: 10.0,
    showNotch: true,
    showHomeIndicator: false,
    isSamsung: true,
  );

  /// Samsung Galaxy Z Flip 6 configuration (6.7" 22:9)
  static const DeviceConfig galaxyZFlip6 = DeviceConfig(
    width: 412,
    height: 1004,
    devicePixelRatio: 2.625,
    borderRadius: 36.0,
    borderWidth: 10.0,
    showNotch: true,
    showHomeIndicator: false,
    isSamsung: true,
  );

  /// Google Pixel 9 Pro Fold (Unfolded) configuration (8.0")
  static const DeviceConfig pixel9ProFold = DeviceConfig(
    width: 768,
    height: 812,
    devicePixelRatio: 3.0,
    borderRadius: 24.0,
    borderWidth: 10.0,
    showNotch: true,
    showHomeIndicator: true,
    isSamsung: true,
  );

  /// iPad Pro 11" / iPad Air configuration
  /// Physical resolution: 1668 x 2388 pixels @ 2x scale
  /// Logical resolution (device points): 834 x 1194
  /// Aspect ratio: ~1:1.43
  static const DeviceConfig ipad = DeviceConfig(
    width: 834,
    height: 1194,
    devicePixelRatio: 2.0,
    borderRadius: 18.0,
    borderWidth: 14.0,
    showNotch: false,
    showHomeIndicator: true,
    isSamsung: false,
  );

  /// Samsung Galaxy Tab S9 configuration
  /// Physical resolution: 1600 x 2560 pixels @ 2x scale
  /// Logical resolution (device points): 800 x 1280
  /// Aspect ratio: ~1:1.6 (10:16)
  static const DeviceConfig samsungTablet = DeviceConfig(
    width: 800,
    height: 1280,
    devicePixelRatio: 2.0,
    borderRadius: 20.0,
    borderWidth: 12.0,
    showNotch: false,
    showHomeIndicator: false,
    isSamsung: true,
  );

  /// MacBook Pro 14" configuration
  /// Physical resolution: 3024 x 1964 pixels @ 2x scale
  /// Logical resolution (device points): 1512 x 982
  /// Aspect ratio: ~1.54:1 (standard laptop)
  static const DeviceConfig macbook = DeviceConfig(
    width: 1512,
    height: 982,
    devicePixelRatio: 2.0,
    borderRadius: 16.0,
    borderWidth: 16.0,
    borderColor: Color(0xFF2D2D2D),
    showNotch: true,
    showHomeIndicator: false,
    isSamsung: false,
    isDesktop: true,
  );

  /// Microsoft Surface Pro configuration
  /// Physical resolution: 2736 x 1824 pixels @ 2x scale
  /// Logical resolution (device points): 1368 x 912
  /// Aspect ratio: 3:2
  static const DeviceConfig surface = DeviceConfig(
    width: 1368,
    height: 912,
    devicePixelRatio: 2.0,
    borderRadius: 12.0,
    borderWidth: 18.0,
    borderColor: Color(0xFF1a1a1a),
    showNotch: false,
    showHomeIndicator: false,
    isSamsung: false,
    isDesktop: true,
  );

  /// Apple Watch Series 10 (45mm) configuration
  /// Physical resolution: 396 x 484 pixels @ 2x scale
  /// Logical resolution (device points): 198 x 242
  /// Has rounded square display
  static const DeviceConfig appleWatch = DeviceConfig(
    width: 198,
    height: 242,
    devicePixelRatio: 2.0,
    borderRadius: 52.0,
    borderWidth: 8.0,
    borderColor: Color(0xFF2D2D2D),
    showNotch: false,
    showHomeIndicator: false,
    isSamsung: false,
    isWatch: true,
  );

  /// Screen only configuration (no device frame, just screen)
  /// Uses mobile dimensions by default
  static const DeviceConfig screenOnly = DeviceConfig(
    width: 393,
    height: 852,
    devicePixelRatio: 3.0,
    borderRadius: 0.0,
    borderWidth: 0.0,
    showNotch: false,
    showHomeIndicator: false,
    isSamsung: false,
  );

  /// Get configuration for a specific device mode
  static DeviceConfig fromMode(DeviceMode mode) {
    switch (mode) {
      case DeviceMode.iphone17ProMax:
        return iphone17ProMax;
      case DeviceMode.iphone17Pro:
        return iphone17Pro;
      case DeviceMode.iphone17:
        return iphone17;
      case DeviceMode.iphone16ProMax:
        return iphone16ProMax;
      case DeviceMode.iphone16Pro:
        return iphone16Pro;
      case DeviceMode.iphone16Plus:
        return iphone16Plus;
      case DeviceMode.iphone16:
        return iphone16;
      case DeviceMode.iphone:
        return iphone;
      case DeviceMode.galaxyS26Ultra:
        return galaxyS26Ultra;
      case DeviceMode.galaxyS26Plus:
        return galaxyS26Plus;
      case DeviceMode.galaxyS26:
        return galaxyS26;
      case DeviceMode.galaxyS25Ultra:
        return galaxyS25Ultra;
      case DeviceMode.galaxyS25:
      case DeviceMode.samsungPhone:
        return samsungPhone;
      case DeviceMode.pixel10ProXL:
        return pixel10ProXL;
      case DeviceMode.pixel10Pro:
        return pixel10Pro;
      case DeviceMode.pixel10:
        return pixel10;
      case DeviceMode.pixel9a:
        return pixel9a;
      case DeviceMode.galaxyZFold6:
        return galaxyZFold6;
      case DeviceMode.galaxyZFlip6:
        return galaxyZFlip6;
      case DeviceMode.pixel9ProFold:
        return pixel9ProFold;
      case DeviceMode.ipad:
        return ipad;
      case DeviceMode.samsungTablet:
        return samsungTablet;
      case DeviceMode.macbook:
        return macbook;
      case DeviceMode.surface:
        return surface;
      case DeviceMode.appleWatch:
        return appleWatch;
      case DeviceMode.screenOnly:
        return screenOnly;
    }
  }

  /// Create a copy with modified properties
  DeviceConfig copyWith({
    double? width,
    double? height,
    double? devicePixelRatio,
    double? borderRadius,
    double? borderWidth,
    Color? borderColor,
    Color? backgroundColor,
    List<BoxShadow>? shadows,
    bool? showNotch,
    bool? showHomeIndicator,
    bool? isSamsung,
    bool? isDesktop,
    bool? isWatch,
  }) {
    return DeviceConfig(
      width: width ?? this.width,
      height: height ?? this.height,
      devicePixelRatio: devicePixelRatio ?? this.devicePixelRatio,
      borderRadius: borderRadius ?? this.borderRadius,
      borderWidth: borderWidth ?? this.borderWidth,
      borderColor: borderColor ?? this.borderColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      shadows: shadows ?? this.shadows,
      showNotch: showNotch ?? this.showNotch,
      showHomeIndicator: showHomeIndicator ?? this.showHomeIndicator,
      isSamsung: isSamsung ?? this.isSamsung,
      isDesktop: isDesktop ?? this.isDesktop,
      isWatch: isWatch ?? this.isWatch,
    );
  }
}
