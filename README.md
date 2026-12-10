# Device Wrapper Preview

[![pub package](https://img.shields.io/pub/v/device_wrapper_preview.svg)](https://pub.dev/packages/device_wrapper_preview)
[![Live Preview](https://img.shields.io/badge/Live%20Preview-GitHub%20Pages-blue?logo=github)](https://nileshsenta.github.io/device_wrapper_preview/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A Flutter package to wrap pages with realistic device frames (iPhone, Samsung Galaxy, Google Pixel, Foldables, iPad, Galaxy Tab, MacBook, Surface, and Apple Watch) for web and desktop preview. Features a collapsible right-side **Preview Controls** panel, realistic iPhone PNG frames, auto-scaling, status bar, notch/camera & home indicator toggles, orientation rotation, light/dark themes, instant PNG screenshot downloads, and keyboard shortcuts.

🔗 **Live Preview:** [https://nileshsenta.github.io/device_wrapper_preview/](https://nileshsenta.github.io/device_wrapper_preview/)

## Features

- 📱 **25+ Device Presets**:
  - **iPhone**: iPhone 17 Pro Max, iPhone 17 Pro, iPhone 17, iPhone 16 Pro Max, iPhone 16 Pro, iPhone 16 Plus, iPhone 16
  - **Samsung Galaxy**: Galaxy S26 Ultra, Galaxy S26+, Galaxy S26, Galaxy S25 Ultra, Galaxy S25
  - **Google Pixel**: Pixel 10 Pro XL, Pixel 10 Pro, Pixel 10, Pixel 9a
  - **Foldables**: Galaxy Z Fold 6 (Unfolded), Galaxy Z Flip 6, Pixel 9 Pro Fold (Unfolded)
  - **Tablets, Desktop & Watch**: iPad Pro, Galaxy Tab, MacBook Pro, Surface Pro, Apple Watch, plus Screen Only mode
- 🎛️ **Right-Side Preview Controls Sidebar**: Collapsible, category-tabbed device picker and live toggles for Device Frame, Orientation, Dark Mode, Status Bar, Notch/Camera, Home Indicator, and Actions
- 🖼️ **Realistic iPhone Frame**: Portrait iPhone models always render with a photo-realistic PNG bezel and high-fidelity status bar
- ⚫ **Dynamic Island & Punch-Hole Camera**: Accurate notch/camera overlays that rotate properly in landscape
- 💻 **Desktop & Watch Frames**: MacBook Pro and Surface Pro with laptop body frames, and Apple Watch with Digital Crown, side button, and watch bands
- 📸 **One-Click Screenshot Download**: Captures the device frame at high resolution and downloads it as a `.png` file (browser download on web, saved to `Downloads` on desktop)
- ⚙️ **Highly Configurable**: Enable/disable the options panel (`showOptions`), restrict `availableDevices`, toggle individual controls, set initial states, and listen to callbacks
- 🎨 **Themes**: Light (white) and Dark (gray) preview backgrounds
- ⌨️ **Keyboard Shortcuts**: Control device selection, rotation, theme, screen mode, wrapper visibility, and screenshots via keyboard
- 📐 **Auto-Scaling & Mobile Detection**: Automatically scales to fit any viewport and detects mobile devices with configurable behavior

## Installation

Add `device_wrapper_preview` to your `pubspec.yaml`:

```yaml
dependencies:
  device_wrapper_preview: ^1.2.2
```

Then run:

```bash
flutter pub get
```

## Usage

### Basic Usage

```dart
import 'package:device_wrapper_preview/device_wrapper_preview.dart';
import 'package:flutter/material.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: DeviceWrapper(
        initialMode: DeviceMode.iphone17Pro,
        initialTheme: WrapperTheme.light,
        initialOrientation: DeviceOrientation.portrait,
        child: const MyHomePage(),
      ),
    );
  }
}
```

### Full Configuration Example

```dart
import 'dart:ui' as ui;
import 'package:device_wrapper_preview/device_wrapper_preview.dart';
import 'package:flutter/material.dart';

DeviceWrapper(
  // Initial state
  enabled: true,
  initialMode: DeviceMode.iphone17Pro,
  initialTheme: WrapperTheme.light,
  initialOrientation: DeviceOrientation.portrait,
  initialScreenOnly: false,
  initialShowStatusBar: true,
  initialShowNotch: true,          // null = use each device's default
  initialShowHomeIndicator: false, // hidden by default
  backgroundColor: null,
  mobileDeviceBehavior: MobileDeviceBehavior.showToggle,

  // Options sidebar & custom device list
  showOptions: true,
  initialSidebarOpen: true,
  availableDevices: const [
    DeviceMode.iphone17ProMax,
    DeviceMode.iphone17Pro,
    DeviceMode.iphone16,
    DeviceMode.galaxyS26Ultra,
    DeviceMode.pixel10Pro,
    DeviceMode.galaxyZFold6,
    DeviceMode.ipad,
    DeviceMode.macbook,
  ],

  // Enable / disable individual sidebar options
  showDeviceSelector: true,
  showFrameToggle: true,
  showOrientationToggle: true,
  showThemeToggle: true,
  showStatusBarToggle: true,
  showNotchToggle: true,
  showHomeIndicatorToggle: true,
  showScreenshotButton: true,
  showHideWrapperButton: true,
  enableKeyboardShortcuts: true,

  // Callbacks
  onModeChanged: (DeviceMode mode) {
    debugPrint('Device mode changed to: ${mode.displayName}');
  },
  onThemeChanged: (WrapperTheme theme) {
    debugPrint('Theme changed to: $theme');
  },
  onOrientationChanged: (DeviceOrientation orientation) {
    debugPrint('Orientation changed to: $orientation');
  },
  onScreenshot: (ui.Image image) {
    debugPrint('Screenshot taken: ${image.width}x${image.height}');
  },

  child: const MyApp(),
)
```

### Custom Device Configuration

```dart
DeviceWrapper(
  initialMode: DeviceMode.iphone,
  mobileConfig: const DeviceConfig(
    width: 375,
    height: 812,
    borderRadius: 44.0,
    borderWidth: 5.0,
    borderColor: Colors.black,
    showNotch: true,
    showHomeIndicator: false,
  ),
  child: const MyApp(),
)
```

## Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `Ctrl+Shift+S` | Download screenshot |
| `Ctrl+Shift+R` | Rotate device (portrait/landscape) |
| `Ctrl+Shift+T` | Toggle theme (light/dark) |
| `Ctrl+Shift+D` | Toggle device/screen mode |
| `Ctrl+Shift+W` | Toggle wrapper visibility |
| `Ctrl+Shift+1` | Select iPhone |
| `Ctrl+Shift+2` | Select Galaxy S25 |
| `Ctrl+Shift+3` | Select iPad |
| `Ctrl+Shift+4` | Select Galaxy Tab |
| `Ctrl+Shift+5` | Select MacBook |
| `Ctrl+Shift+6` | Select Surface |
| `Ctrl+Shift+7` | Select Apple Watch |

## API Reference

### DeviceWrapper

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `child` | `Widget` | required | The widget to wrap inside the device frame |
| `initialMode` | `DeviceMode` | `DeviceMode.iphone` | Initial device mode |
| `initialTheme` | `WrapperTheme` | `WrapperTheme.light` | Initial theme (`light` / `dark`) |
| `initialOrientation` | `DeviceOrientation` | `DeviceOrientation.portrait` | Initial orientation (`portrait` / `landscape`) |
| `initialScreenOnly` | `bool` | `false` | Start in screen-only mode without device frame |
| `initialShowStatusBar` | `bool` | `true` | Initial visibility of the simulated status bar |
| `initialShowNotch` | `bool?` | `null` | Override initial notch/camera visibility (`null` = device default) |
| `initialShowHomeIndicator` | `bool?` | `false` | Override initial home indicator visibility |
| `showOptions` | `bool` | `true` | Whether to show the right-side Preview Controls sidebar & toggle |
| `showSidebar` | `bool` | `true` | Whether to show the right-side options sidebar |
| `initialSidebarOpen` | `bool` | `true` | Whether the sidebar starts expanded |
| `availableDevices` | `List<DeviceMode>?` | `null` | Optional subset of devices shown in the selector |
| `showDeviceSelector` | `bool` | `true` | Show device selector in the sidebar |
| `showFrameToggle` | `bool` | `true` | Show Device Frame toggle in the sidebar |
| `showOrientationToggle` | `bool` | `true` | Show Landscape toggle in the sidebar |
| `showThemeToggle` | `bool` | `true` | Show Dark Mode toggle in the sidebar |
| `showStatusBarToggle` | `bool` | `true` | Show Status Bar toggle in the sidebar |
| `showNotchToggle` | `bool` | `true` | Show Notch / Camera toggle in the sidebar |
| `showHomeIndicatorToggle` | `bool` | `true` | Show Home Indicator toggle in the sidebar |
| `showScreenshotButton` | `bool` | `true` | Show Download Screenshot button in the sidebar |
| `showHideWrapperButton` | `bool` | `true` | Show Hide Wrapper button in the sidebar |
| `enableKeyboardShortcuts` | `bool` | `true` | Enable `Ctrl+Shift+...` keyboard shortcuts |
| `mobileConfig` | `DeviceConfig?` | `null` | Custom configuration for mobile mode |
| `tabletConfig` | `DeviceConfig?` | `null` | Custom configuration for tablet mode |
| `onModeChanged` | `ValueChanged<DeviceMode>?` | `null` | Callback when device mode changes |
| `onThemeChanged` | `ValueChanged<WrapperTheme>?` | `null` | Callback when wrapper theme changes |
| `onOrientationChanged` | `ValueChanged<DeviceOrientation>?` | `null` | Callback when device orientation changes |
| `onScreenshot` | `ValueChanged<ui.Image>?` | `null` | Callback when screenshot is captured |
| `enabled` | `bool` | `true` | Whether the wrapper is enabled |
| `backgroundColor` | `Color?` | `null` | Background color outside the device frame |
| `mobileDeviceBehavior` | `MobileDeviceBehavior` | `showToggle` | Behavior when running on mobile devices |

## Device Specifications

| Category | Device | Logical Resolution | Pixel Ratio |
|----------|--------|-------------------|-------------|
| iPhone | iPhone 17 Pro Max | 440 × 956 | 3.0 |
| iPhone | iPhone 17 Pro / 17 | 402 × 874 | 3.0 |
| iPhone | iPhone 16 Pro Max | 440 × 956 | 3.0 |
| iPhone | iPhone 16 Pro | 402 × 874 | 3.0 |
| iPhone | iPhone 16 Plus | 430 × 932 | 3.0 |
| iPhone | iPhone 16 | 393 × 852 | 3.0 |
| Galaxy | Galaxy S26 Ultra | 412 × 915 | 3.5 |
| Galaxy | Galaxy S26+ | 412 × 892 | 3.5 |
| Galaxy | Galaxy S26 | 384 × 832 | 2.8125 |
| Galaxy | Galaxy S25 Ultra | 412 × 915 | 3.5 |
| Galaxy | Galaxy S25 | 384 × 832 | 2.8125 |
| Pixel | Pixel 10 Pro XL | 448 × 998 | 3.0 |
| Pixel | Pixel 10 Pro / 10 / 9a | 412 × 915 | 2.625–3.0 |
| Foldable | Galaxy Z Fold 6 (Unfolded) | 716 × 844 | 3.0 |
| Foldable | Galaxy Z Flip 6 | 412 × 1004 | 2.625 |
| Foldable | Pixel 9 Pro Fold (Unfolded) | 768 × 812 | 3.0 |
| Tablet | iPad Pro 11" | 834 × 1194 | 2.0 |
| Tablet | Galaxy Tab S9 | 800 × 1280 | 2.0 |
| Desktop | MacBook Pro 14" | 1512 × 982 | 2.0 |
| Desktop | Surface Pro | 1368 × 912 | 2.0 |
| Watch | Apple Watch | 198 × 242 | 2.0 |

## Example

Check out the [example](example/) directory for a complete demo app showcasing all features.

## License

MIT License - see the [LICENSE](LICENSE) file for details.

## Author

- [Nilesh Senta](https://github.com/nileshsenta) — [device_wrapper_preview](https://github.com/nileshsenta/device_wrapper_preview)

## Credits

- Based on `device_wrapper` and [@xapple](https://github.com/xapple)'s iPhone frame and status bar enhancement work.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for version history.
