/// Enum representing the device mode for the wrapper
enum DeviceMode {
  /// iPhone 17 Pro Max (440x956)
  iphone17ProMax,

  /// iPhone 17 Pro (402x874)
  iphone17Pro,

  /// iPhone 17 (402x874)
  iphone17,

  /// iPhone 16 Pro Max (440x956)
  iphone16ProMax,

  /// iPhone 16 Pro (402x874)
  iphone16Pro,

  /// iPhone 16 Plus (430x932)
  iphone16Plus,

  /// iPhone 16 (393x852)
  iphone16,

  /// iPhone 16 Pro (393x852, legacy alias)
  iphone,

  /// Samsung Galaxy S26 Ultra (412x915)
  galaxyS26Ultra,

  /// Samsung Galaxy S26+ (412x892)
  galaxyS26Plus,

  /// Samsung Galaxy S26 (384x832)
  galaxyS26,

  /// Samsung Galaxy S25 Ultra (412x915)
  galaxyS25Ultra,

  /// Samsung Galaxy S25 (384x832)
  galaxyS25,

  /// Samsung Galaxy S25 (384x832, legacy alias)
  samsungPhone,

  /// Google Pixel 10 Pro XL (448x998)
  pixel10ProXL,

  /// Google Pixel 10 Pro (412x915)
  pixel10Pro,

  /// Google Pixel 10 (412x915)
  pixel10,

  /// Google Pixel 9a (412x915)
  pixel9a,

  /// Samsung Galaxy Z Fold 6 Unfolded (716x844)
  galaxyZFold6,

  /// Samsung Galaxy Z Flip 6 (412x1004)
  galaxyZFlip6,

  /// Google Pixel 9 Pro Fold Unfolded (768x812)
  pixel9ProFold,

  /// iPad Pro 11" (834x1194)
  ipad,

  /// Samsung Galaxy Tab S9 (800x1280)
  samsungTablet,

  /// MacBook Pro 14" (1512x982 logical)
  macbook,

  /// Microsoft Surface Pro (1368x912 logical)
  surface,

  /// Apple Watch Series 10 (198x242)
  appleWatch,

  /// Screen only mode - just the screen without device frame
  screenOnly,
}

/// Extension to provide additional properties for DeviceMode
extension DeviceModeExtension on DeviceMode {
  /// Get the display name for the device mode
  String get displayName {
    switch (this) {
      case DeviceMode.iphone17ProMax:
        return 'iPhone 17 Pro Max';
      case DeviceMode.iphone17Pro:
        return 'iPhone 17 Pro';
      case DeviceMode.iphone17:
        return 'iPhone 17';
      case DeviceMode.iphone16ProMax:
        return 'iPhone 16 Pro Max';
      case DeviceMode.iphone16Pro:
        return 'iPhone 16 Pro';
      case DeviceMode.iphone16Plus:
        return 'iPhone 16 Plus';
      case DeviceMode.iphone16:
        return 'iPhone 16';
      case DeviceMode.iphone:
        return 'iPhone 16 Pro';
      case DeviceMode.galaxyS26Ultra:
        return 'Galaxy S26 Ultra';
      case DeviceMode.galaxyS26Plus:
        return 'Galaxy S26+';
      case DeviceMode.galaxyS26:
        return 'Galaxy S26';
      case DeviceMode.galaxyS25Ultra:
        return 'Galaxy S25 Ultra';
      case DeviceMode.galaxyS25:
      case DeviceMode.samsungPhone:
        return 'Galaxy S25';
      case DeviceMode.pixel10ProXL:
        return 'Pixel 10 Pro XL';
      case DeviceMode.pixel10Pro:
        return 'Pixel 10 Pro';
      case DeviceMode.pixel10:
        return 'Pixel 10';
      case DeviceMode.pixel9a:
        return 'Pixel 9a';
      case DeviceMode.galaxyZFold6:
        return 'Galaxy Z Fold 6';
      case DeviceMode.galaxyZFlip6:
        return 'Galaxy Z Flip 6';
      case DeviceMode.pixel9ProFold:
        return 'Pixel 9 Pro Fold';
      case DeviceMode.ipad:
        return 'iPad Pro';
      case DeviceMode.samsungTablet:
        return 'Galaxy Tab';
      case DeviceMode.macbook:
        return 'MacBook Pro';
      case DeviceMode.surface:
        return 'Surface Pro';
      case DeviceMode.appleWatch:
        return 'Apple Watch';
      case DeviceMode.screenOnly:
        return 'Screen Only';
    }
  }

  /// Get short name for toggle button
  String get shortName {
    switch (this) {
      case DeviceMode.iphone17ProMax:
        return '17 Pro Max';
      case DeviceMode.iphone17Pro:
        return '17 Pro';
      case DeviceMode.iphone17:
        return 'iPhone 17';
      case DeviceMode.iphone16ProMax:
        return '16 Pro Max';
      case DeviceMode.iphone16Pro:
        return '16 Pro';
      case DeviceMode.iphone16Plus:
        return '16 Plus';
      case DeviceMode.iphone16:
        return 'iPhone 16';
      case DeviceMode.iphone:
        return 'iPhone';
      case DeviceMode.galaxyS26Ultra:
        return 'S26 Ultra';
      case DeviceMode.galaxyS26Plus:
        return 'S26+';
      case DeviceMode.galaxyS26:
        return 'S26';
      case DeviceMode.galaxyS25Ultra:
        return 'S25 Ultra';
      case DeviceMode.galaxyS25:
        return 'S25';
      case DeviceMode.samsungPhone:
        return 'Galaxy';
      case DeviceMode.pixel10ProXL:
        return '10 Pro XL';
      case DeviceMode.pixel10Pro:
        return '10 Pro';
      case DeviceMode.pixel10:
        return 'Pixel 10';
      case DeviceMode.pixel9a:
        return 'Pixel 9a';
      case DeviceMode.galaxyZFold6:
        return 'Z Fold 6';
      case DeviceMode.galaxyZFlip6:
        return 'Z Flip 6';
      case DeviceMode.pixel9ProFold:
        return 'Pixel Fold';
      case DeviceMode.ipad:
        return 'iPad';
      case DeviceMode.samsungTablet:
        return 'Tab';
      case DeviceMode.macbook:
        return 'MacBook';
      case DeviceMode.surface:
        return 'Surface';
      case DeviceMode.appleWatch:
        return 'Watch';
      case DeviceMode.screenOnly:
        return 'Screen';
    }
  }

  /// Check if this is an iPhone mode
  bool get isIphone {
    return this == DeviceMode.iphone ||
        this == DeviceMode.iphone17ProMax ||
        this == DeviceMode.iphone17Pro ||
        this == DeviceMode.iphone17 ||
        this == DeviceMode.iphone16ProMax ||
        this == DeviceMode.iphone16Pro ||
        this == DeviceMode.iphone16Plus ||
        this == DeviceMode.iphone16;
  }

  /// Check if this is a foldable phone mode
  bool get isFoldable {
    return this == DeviceMode.galaxyZFold6 ||
        this == DeviceMode.galaxyZFlip6 ||
        this == DeviceMode.pixel9ProFold;
  }

  /// Check if this is a phone mode
  bool get isPhone {
    return isIphone ||
        this == DeviceMode.samsungPhone ||
        this == DeviceMode.galaxyS26Ultra ||
        this == DeviceMode.galaxyS26Plus ||
        this == DeviceMode.galaxyS26 ||
        this == DeviceMode.galaxyS25Ultra ||
        this == DeviceMode.galaxyS25 ||
        this == DeviceMode.pixel10ProXL ||
        this == DeviceMode.pixel10Pro ||
        this == DeviceMode.pixel10 ||
        this == DeviceMode.pixel9a ||
        isFoldable;
  }

  /// Check if this is a tablet mode
  bool get isTablet {
    return this == DeviceMode.ipad || this == DeviceMode.samsungTablet;
  }

  /// Check if this is a desktop/laptop mode
  bool get isDesktop {
    return this == DeviceMode.macbook || this == DeviceMode.surface;
  }

  /// Check if this is a watch mode
  bool get isWatch {
    return this == DeviceMode.appleWatch;
  }

  /// Get the icon for the device mode
  String get iconName {
    if (isPhone) return 'phone_android';
    if (isTablet) return 'tablet_android';
    if (isDesktop) return 'laptop';
    if (isWatch) return 'watch';
    return 'crop_free';
  }

  /// Get category name for grouping in UI
  String get category {
    if (isFoldable) return 'Foldable';
    if (isPhone) return 'Phone';
    if (isTablet) return 'Tablet';
    if (isDesktop) return 'Desktop';
    if (isWatch) return 'Watch';
    return 'Other';
  }
}
