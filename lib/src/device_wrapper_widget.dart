import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show kIsWeb, TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'device_mode.dart';
import 'device_config.dart';
import 'screenshot_downloader.dart';

/// Behavior when running on a mobile device
enum MobileDeviceBehavior {
  /// Always show the device frame wrapper
  alwaysShowFrame,

  /// Always render child directly without frame
  alwaysHideFrame,

  /// Show a toggle to let user choose
  showToggle,
}

/// Orientation mode for devices
enum DeviceOrientation {
  /// Portrait mode (taller than wide)
  portrait,

  /// Landscape mode (wider than tall)
  landscape,
}

/// Theme mode for the wrapper
enum WrapperTheme {
  /// Light theme with white background
  light,

  /// Dark theme with gray background
  dark,
}

/// A widget that wraps its child in a device frame with fixed dimensions.
///
/// This is useful for previewing mobile/tablet layouts on web or desktop,
/// simulating how the app would look on actual devices.
///
/// Keyboard Shortcuts:
/// - Ctrl+Shift+S: Take screenshot
/// - Ctrl+Shift+R: Rotate device (portrait/landscape)
/// - Ctrl+Shift+T: Toggle theme (light/dark)
/// - Ctrl+Shift+D: Toggle device/screen mode
/// - Ctrl+Shift+W: Toggle wrapper visibility
/// - Ctrl+Shift+1-7: Select device (1=iPhone, 2=Galaxy, 3=iPad, 4=Tab, 5=MacBook, 6=Surface, 7=Watch)
///
/// Example usage:
/// ```dart
/// DeviceWrapper(
///   initialMode: DeviceMode.iphone,
///   showModeToggle: true,
///   child: MyApp(),
/// )
/// ```
class DeviceWrapper extends StatefulWidget {
  /// The child widget to wrap inside the device frame
  final Widget child;

  /// Initial device mode (mobile or tablet)
  final DeviceMode initialMode;

  /// Whether to show the mode toggle button
  final bool showModeToggle;

  /// Custom configuration for mobile mode
  final DeviceConfig? mobileConfig;

  /// Custom configuration for tablet mode
  final DeviceConfig? tabletConfig;

  /// Callback when device mode changes
  final ValueChanged<DeviceMode>? onModeChanged;

  /// Whether the wrapper is enabled (if false, child is rendered directly)
  final bool enabled;

  /// Background color for the area outside the device frame
  final Color? backgroundColor;

  /// Behavior when app is running on a mobile device (iOS/Android)
  /// - [MobileDeviceBehavior.alwaysShowFrame]: Always show device frame
  /// - [MobileDeviceBehavior.alwaysHideFrame]: Always render child directly
  /// - [MobileDeviceBehavior.showToggle]: Show toggle to let user choose
  final MobileDeviceBehavior mobileDeviceBehavior;

  /// Initial theme mode
  final WrapperTheme initialTheme;

  /// Initial orientation
  final DeviceOrientation initialOrientation;

  /// Callback when screenshot is taken
  final ValueChanged<ui.Image>? onScreenshot;

  /// Whether to start with the photo-realistic iPhone PNG frame active.
  /// Only applies when [initialMode] is [DeviceMode.iphone].
  final bool initialRealisticFrame;

  /// Whether to show the options sidebar and its toggle button.
  final bool showOptions;

  /// Whether to show the right-side options sidebar and its toggle button.
  final bool showSidebar;

  /// Whether the right-side options sidebar starts expanded.
  final bool initialSidebarOpen;

  /// Custom list of devices to show in the selector.
  /// If null, all built-in devices are shown.
  final List<DeviceMode>? availableDevices;

  /// Whether to show the device selector section in the sidebar.
  final bool showDeviceSelector;

  /// Whether to show the Device Frame (Device / Screen Only) toggle.
  final bool showFrameToggle;

  /// Whether to show the Landscape / Portrait orientation toggle.
  final bool showOrientationToggle;

  /// Whether to show the Dark / Light theme toggle.
  final bool showThemeToggle;

  /// Whether to show the Status Bar toggle.
  final bool showStatusBarToggle;

  /// Whether to show the Notch / Camera toggle.
  final bool showNotchToggle;

  /// Whether to show the Home Indicator toggle.
  final bool showHomeIndicatorToggle;

  /// Whether to show the Screenshot action button.
  final bool showScreenshotButton;

  /// Whether to show the Hide Wrapper action button.
  final bool showHideWrapperButton;

  /// Whether keyboard shortcuts (Ctrl+Shift+...) are enabled.
  final bool enableKeyboardShortcuts;

  /// Initial visibility of the simulated device status bar.
  final bool initialShowStatusBar;

  /// Optional initial override for showing the device notch / camera.
  /// If null, uses each device's default configuration.
  final bool? initialShowNotch;

  /// Optional initial override for showing the home indicator.
  /// If null, uses each device's default configuration.
  final bool? initialShowHomeIndicator;

  /// Whether to start in screen-only mode (without device frame).
  final bool initialScreenOnly;

  /// Callback when wrapper theme changes.
  final ValueChanged<WrapperTheme>? onThemeChanged;

  /// Callback when device orientation changes.
  final ValueChanged<DeviceOrientation>? onOrientationChanged;

  const DeviceWrapper({
    super.key,
    required this.child,
    this.initialMode = DeviceMode.iphone,
    this.showModeToggle = false,
    this.mobileConfig,
    this.tabletConfig,
    this.onModeChanged,
    this.enabled = true,
    this.backgroundColor,
    this.mobileDeviceBehavior = MobileDeviceBehavior.showToggle,
    this.initialTheme = WrapperTheme.light,
    this.initialOrientation = DeviceOrientation.portrait,
    this.onScreenshot,
    this.initialRealisticFrame = false,
    this.showOptions = true,
    this.showSidebar = true,
    this.initialSidebarOpen = true,
    this.availableDevices,
    this.showDeviceSelector = true,
    this.showFrameToggle = true,
    this.showOrientationToggle = true,
    this.showThemeToggle = true,
    this.showStatusBarToggle = true,
    this.showNotchToggle = true,
    this.showHomeIndicatorToggle = true,
    this.showScreenshotButton = true,
    this.showHideWrapperButton = true,
    this.enableKeyboardShortcuts = true,
    this.initialShowStatusBar = true,
    this.initialShowNotch,
    this.initialShowHomeIndicator = false,
    this.initialScreenOnly = false,
    this.onThemeChanged,
    this.onOrientationChanged,
  });

  @override
  State<DeviceWrapper> createState() => _DeviceWrapperState();
}

class _DeviceWrapperState extends State<DeviceWrapper>
    with SingleTickerProviderStateMixin {
  late DeviceMode _currentMode;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _showDeviceFrame = true;
  bool _isScreenOnly = false;
  DeviceMode _lastDeviceMode = DeviceMode.iphone;
  late WrapperTheme _theme;
  late DeviceOrientation _orientation;
  bool _wrapperEnabled = true;
  bool _isSidebarOpen = true;
  bool _isDevicePickerExpanded = false;
  int _selectedDeviceTabIndex = 0;
  bool _showStatusBar = true;
  bool? _showNotchOverride;
  bool? _showHomeIndicatorOverride;
  final GlobalKey _screenshotKey = GlobalKey();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _deviceTabScrollController = ScrollController();

  /// Check if running on a mobile device (iOS or Android, not web)
  bool get _isOnMobileDevice {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android;
  }

  /// Get background color based on theme
  Color get _backgroundColor {
    if (widget.backgroundColor != null) return widget.backgroundColor!;
    return _theme == WrapperTheme.light
        ? const Color(0xFFF5F5F5)
        : const Color(0xFF2D2D2D);
  }

  /// Get text/icon color based on theme
  Color get _foregroundColor {
    return _theme == WrapperTheme.light
        ? const Color(0xFF333333)
        : const Color(0xFFFFFFFF);
  }

  /// Get button background color based on theme
  Color get _buttonBackgroundColor {
    return _theme == WrapperTheme.light
        ? Colors.black.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.1);
  }

  /// Get active button background color based on theme
  Color get _activeButtonBackgroundColor {
    return _theme == WrapperTheme.light
        ? Colors.black.withValues(alpha: 0.15)
        : Colors.white.withValues(alpha: 0.25);
  }

  /// Get border color based on theme
  Color get _borderColor {
    return _theme == WrapperTheme.light
        ? Colors.black.withValues(alpha: 0.15)
        : Colors.white.withValues(alpha: 0.2);
  }

  @override
  void initState() {
    super.initState();
    _isScreenOnly = widget.initialScreenOnly;
    _lastDeviceMode = widget.initialMode;
    _currentMode =
        _isScreenOnly ? DeviceMode.screenOnly : widget.initialMode;
    _theme = widget.initialTheme;
    _orientation = widget.initialOrientation;
    _isSidebarOpen = widget.initialSidebarOpen;
    _showStatusBar = widget.initialShowStatusBar;
    _showNotchOverride = widget.initialShowNotch;
    _showHomeIndicatorOverride = widget.initialShowHomeIndicator;

    // Set initial device frame visibility based on mobile behavior
    if (_isOnMobileDevice) {
      switch (widget.mobileDeviceBehavior) {
        case MobileDeviceBehavior.alwaysShowFrame:
          _showDeviceFrame = true;
          break;
        case MobileDeviceBehavior.alwaysHideFrame:
          _showDeviceFrame = false;
          break;
        case MobileDeviceBehavior.showToggle:
          _showDeviceFrame = false; // Default to hide on mobile
          break;
      }
    }

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _focusNode.dispose();
    _deviceTabScrollController.dispose();
    super.dispose();
  }

  /// Handle keyboard shortcuts
  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (!widget.enableKeyboardShortcuts) return KeyEventResult.ignored;
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final bool isCtrlPressed = HardwareKeyboard.instance.isControlPressed;
    final bool isShiftPressed = HardwareKeyboard.instance.isShiftPressed;

    // Ctrl+Shift+S - Screenshot
    if (isCtrlPressed &&
        isShiftPressed &&
        event.logicalKey == LogicalKeyboardKey.keyS) {
      _takeScreenshot();
      return KeyEventResult.handled;
    }

    // Ctrl+Shift+R - Rotate
    if (isCtrlPressed &&
        isShiftPressed &&
        event.logicalKey == LogicalKeyboardKey.keyR) {
      _toggleOrientation();
      return KeyEventResult.handled;
    }

    // Ctrl+Shift+T - Toggle theme
    if (isCtrlPressed &&
        isShiftPressed &&
        event.logicalKey == LogicalKeyboardKey.keyT) {
      _toggleTheme();
      return KeyEventResult.handled;
    }

    // Ctrl+Shift+D - Toggle device/screen
    if (isCtrlPressed &&
        isShiftPressed &&
        event.logicalKey == LogicalKeyboardKey.keyD) {
      _toggleScreenOnly();
      return KeyEventResult.handled;
    }

    // Ctrl+Shift+W - Toggle wrapper
    if (isCtrlPressed &&
        isShiftPressed &&
        event.logicalKey == LogicalKeyboardKey.keyW) {
      _toggleWrapper();
      return KeyEventResult.handled;
    }

    // 1-7 keys for device selection (with Ctrl+Shift)
    if (isCtrlPressed && isShiftPressed) {
      if (event.logicalKey == LogicalKeyboardKey.digit1) {
        _selectDevice(DeviceMode.iphone);
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.digit2) {
        _selectDevice(DeviceMode.samsungPhone);
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.digit3) {
        _selectDevice(DeviceMode.ipad);
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.digit4) {
        _selectDevice(DeviceMode.samsungTablet);
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.digit5) {
        _selectDevice(DeviceMode.macbook);
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.digit6) {
        _selectDevice(DeviceMode.surface);
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.digit7) {
        _selectDevice(DeviceMode.appleWatch);
        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  void _selectDevice(DeviceMode mode) {
    if (_lastDeviceMode != mode) {
      setState(() {
        _lastDeviceMode = mode;
        if (!_isScreenOnly) {
          _currentMode = mode;
        }
      });
      widget.onModeChanged?.call(_currentMode);
    }
  }

  void _toggleScreenOnly() async {
    await _animationController.forward();

    setState(() {
      _isScreenOnly = !_isScreenOnly;
      if (_isScreenOnly) {
        _currentMode = DeviceMode.screenOnly;
      } else {
        _currentMode = _lastDeviceMode;
      }
    });

    widget.onModeChanged?.call(_currentMode);

    await _animationController.reverse();
  }

  void _toggleTheme() {
    setState(() {
      _theme =
          _theme == WrapperTheme.light ? WrapperTheme.dark : WrapperTheme.light;
    });
    widget.onThemeChanged?.call(_theme);
  }

  void _toggleOrientation() async {
    await _animationController.forward();

    setState(() {
      _orientation = _orientation == DeviceOrientation.portrait
          ? DeviceOrientation.landscape
          : DeviceOrientation.portrait;
    });
    widget.onOrientationChanged?.call(_orientation);

    await _animationController.reverse();
  }

  void _toggleWrapper() {
    setState(() {
      _wrapperEnabled = !_wrapperEnabled;
    });
  }

  Future<void> _takeScreenshot() async {
    try {
      final dpr = View.of(context).devicePixelRatio;
      // Ensure the current frame is fully drawn before capturing
      await SchedulerBinding.instance.endOfFrame;

      final boundary = _screenshotKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(
        pixelRatio: dpr * 2.0,
      );
      widget.onScreenshot?.call(image);

      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      String? savedLocation;
      if (byteData != null) {
        final pngBytes = byteData.buffer.asUint8List();
        final deviceSlug = _currentMode.displayName
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9]+'), '_');
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final filename = 'screenshot_${deviceSlug}_$timestamp.png';
        savedLocation = await downloadScreenshot(pngBytes, filename);
      }

      // Show feedback
      if (mounted) {
        final message = savedLocation != null
            ? (kIsWeb
                ? 'Screenshot downloaded: $savedLocation'
                : 'Screenshot saved to: $savedLocation')
            : 'Screenshot captured!';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor:
                _theme == WrapperTheme.light ? Colors.black87 : Colors.white70,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint('Screenshot failed: $e');
    }
  }

  DeviceConfig get _currentConfig {
    // For screen only mode, use the last device's config
    if (_isScreenOnly) {
      return _getConfigForMode(_lastDeviceMode).copyWith(
        borderRadius: 12.0,
        borderWidth: 0.0,
        showNotch: false,
        showHomeIndicator: false,
      );
    }
    final base = _getConfigForMode(_currentMode);
    return base.copyWith(
      showNotch: _showNotchOverride ?? base.showNotch,
      showHomeIndicator: _showHomeIndicatorOverride ?? base.showHomeIndicator,
    );
  }

  DeviceConfig _getConfigForMode(DeviceMode mode) {
    if (mode == DeviceMode.iphone || mode == DeviceMode.screenOnly) {
      return widget.mobileConfig ?? DeviceConfig.iphone;
    }
    if (mode == DeviceMode.ipad) {
      return widget.tabletConfig ?? DeviceConfig.ipad;
    }
    return DeviceConfig.fromMode(mode);
  }

  @override
  Widget build(BuildContext context) {
    // If wrapper is disabled globally
    if (!widget.enabled || !_wrapperEnabled) {
      return Stack(
        children: [
          widget.child,
          if (!_wrapperEnabled)
            Positioned(
              top: 16,
              right: 16,
              child: _buildReEnableButton(),
            ),
        ],
      );
    }

    // Handle mobile device behavior
    if (_isOnMobileDevice) {
      switch (widget.mobileDeviceBehavior) {
        case MobileDeviceBehavior.alwaysHideFrame:
          return widget.child;
        case MobileDeviceBehavior.showToggle:
          if (!_showDeviceFrame) {
            return _buildMobileToggleOverlay();
          }
          break;
        case MobileDeviceBehavior.alwaysShowFrame:
          break;
      }
    }

    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Material(
          child: Stack(
            children: [
              // Background
              Positioned.fill(
                child: _buildBackground(),
              ),

              // Device frame with aspect ratio
              Positioned.fill(
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Expanded(
                      child: Center(
                        child: _buildDeviceWithAspectRatio(),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),

              // Mobile device toggle
              if (_isOnMobileDevice &&
                  widget.mobileDeviceBehavior ==
                      MobileDeviceBehavior.showToggle)
                Positioned(
                  top: 16,
                  left: 16,
                  child: _buildDeviceFrameToggle(),
                ),

              // Right-side options sidebar
              if (widget.showOptions && widget.showSidebar) ...[
                if (_isSidebarOpen)
                  Positioned(
                    top: 16,
                    bottom: 16,
                    right: 16,
                    child: _buildRightSidebar(),
                  )
                else
                  Positioned(
                    top: 16,
                    right: 16,
                    child: _buildSidebarToggleButton(),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReEnableButton() {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Material(
        color: Colors.transparent,
        child: GestureDetector(
          onTap: _toggleWrapper,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Show Wrapper',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceWithAspectRatio() {
    final config = _currentConfig;

    // Apply orientation
    double deviceWidth = config.width + (config.borderWidth * 2);
    double deviceHeight = config.height + (config.borderWidth * 2);

    // Add laptop body for desktop devices
    if (_currentMode.isDesktop && !_isScreenOnly) {
      deviceHeight += 30; // Laptop base
    }

    // Add watch band space
    if (_currentMode.isWatch && !_isScreenOnly) {
      deviceHeight += 80; // Watch bands
    }

    // Swap for landscape (except desktop and watch which are naturally landscape)
    if (_orientation == DeviceOrientation.landscape &&
        !_currentMode.isDesktop &&
        !_currentMode.isWatch) {
      final temp = deviceWidth;
      deviceWidth = deviceHeight;
      deviceHeight = temp;
    }

    final aspectRatio = deviceWidth / deviceHeight;

    return RepaintBoundary(
      key: _screenshotKey,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: deviceWidth,
              height: deviceHeight,
              child: _buildDeviceFrame(config),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileToggleOverlay() {
    return Stack(
      children: [
        widget.child,
        Positioned(
          top: 16,
          right: 16,
          child: SafeArea(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Material(
                color: Colors.transparent,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _showDeviceFrame = true;
                    });
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Show Frame',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceFrameToggle() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showDeviceFrame = false;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'Hide Frame',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildBackground() {
    final bgColor = _backgroundColor;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.5,
          colors: [
            bgColor.withValues(alpha: 0.95),
            bgColor,
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceFrame(DeviceConfig config) {
    // For screenOnly mode, just render the screen without frame
    if (_currentMode == DeviceMode.screenOnly) {
      return _buildScreenOnly(config);
    }

    // Desktop devices (MacBook, Surface)
    if (_currentMode.isDesktop) {
      return _buildDesktopFrame(config);
    }

    // Watch device
    if (_currentMode.isWatch) {
      return _buildWatchFrame(config);
    }

    // iPhone with photo-realistic PNG frame overlay
    if (_currentMode.isIphone &&
        _orientation == DeviceOrientation.portrait) {
      return _buildIphonePngFrame(config);
    }

    // Phone/Tablet devices
    return _buildMobileFrame(config);
  }

  Widget _buildIphonePngFrame(DeviceConfig config) {
    // Frame dimensions match the Flutter-drawn frame exactly: screen + border on each side.
    // The PNG is scaled to fill this box, so it must have its screen hole in the same
    // relative position (borderWidth inset from each edge).
    final double frameW = config.width  + config.borderWidth * 2;
    final double frameH = config.height + config.borderWidth * 2;

    return SizedBox(
      width: frameW,
      height: frameH,
      child: Stack(
        alignment: Alignment.topLeft,
        children: [
          // App content — sits behind the PNG's transparent screen hole.
          Positioned(
            left: config.borderWidth,
            top:  config.borderWidth,
            width:  config.width,
            height: config.height,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(70),
              child: MediaQuery(
                data: MediaQueryData(
                  size: Size(config.width, config.height),
                  devicePixelRatio: config.devicePixelRatio,
                  padding: EdgeInsets.only(
                    top: _showStatusBar
                        ? (config.showNotch ? 59.0 : 24.0)
                        : (config.showNotch ? 44.0 : 0.0),
                    bottom: config.showHomeIndicator ? 34.0 : 0.0,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.topLeft,
                  children: [
                    Container(color: config.backgroundColor, child: widget.child),
                    if (_showStatusBar) _buildStatusBar(config, false),
                    if (config.showHomeIndicator)
                      Positioned(
                        bottom: 8,
                        left: 0,
                        right: 0,
                        child: _buildHomeIndicator(config),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // PNG frame on top — opaque bezel, transparent screen hole.
          // IgnorePointer so the image doesn't swallow scroll/tap events
          // meant for the app content underneath.
          Positioned.fill(
            child: IgnorePointer(
              child: Image.asset(
                'assets/images/iphone16pro_black.png',
                package: 'device_wrapper_preview',
                fit: BoxFit.fill,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileFrame(DeviceConfig config) {
    final isLandscape = _orientation == DeviceOrientation.landscape;

    double width = config.width + (config.borderWidth * 2);
    double height = config.height + (config.borderWidth * 2);

    if (isLandscape) {
      final temp = width;
      width = height;
      height = temp;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
      width: width,
      height: height,
      decoration: BoxDecoration(
        // Gradient for realistic titanium/aluminum frame
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            config.borderColor.withValues(alpha: 0.95),
            config.borderColor,
            config.borderColor.withValues(alpha: 0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(config.borderRadius),
        boxShadow: config.shadows,
        border: Border.all(
          color: Colors.grey.shade800,
          width: 0.5,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Screen content
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(config.borderWidth),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  config.borderRadius - config.borderWidth,
                ),
                child: Stack(
                  children: [
                    // Main content
                    Container(
                      color: config.backgroundColor,
                      child: MediaQuery(
                        data: MediaQueryData(
                          size: isLandscape
                              ? Size(config.height, config.width)
                              : Size(config.width, config.height),
                          devicePixelRatio: config.devicePixelRatio,
                          padding: EdgeInsets.only(
                            top: _showStatusBar
                                ? (config.showNotch ? 59.0 : 24.0)
                                : (config.showNotch ? 44.0 : 0.0),
                            bottom: config.showHomeIndicator ? 34.0 : 0.0,
                          ),
                        ),
                        child: widget.child,
                      ),
                    ),
                    // Status bar overlay
                    if (_showStatusBar) _buildStatusBar(config, isLandscape),
                    // Home indicator overlay
                    if (config.showHomeIndicator)
                      Positioned(
                        bottom: 8,
                        left: 0,
                        right: 0,
                        child: _buildHomeIndicator(config),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Dynamic Island / Punch hole camera
          if (config.showNotch && _currentMode.isPhone) ...[
            // Base sizes for notch widgets (unrotated)
            () {
              final double notchBaseWidth = config.isSamsung ? 14.0 : 126.0;
              final double notchBaseHeight = config.isSamsung ? 14.0 : 37.0;
              final double notchWidth = isLandscape ? notchBaseHeight : notchBaseWidth;
              final double notchHeight = isLandscape ? notchBaseWidth : notchBaseHeight;

              return Positioned(
                // Center vertically for landscape using computed rotated height
                top: isLandscape ? (height - notchHeight) / 2 : config.borderWidth + 12,
                left: isLandscape ? config.borderWidth + 12 : 0,
                right: isLandscape ? null : 0,
                // Only provide an explicit width when in landscape
                width: isLandscape ? notchWidth : null,
                height: notchHeight,
                child: isLandscape
                    ? RotatedBox(
                        quarterTurns: 1,
                        child: config.isSamsung
                            ? _buildPunchHoleCamera(config)
                            : _buildDynamicIsland(config),
                      )
                    : config.isSamsung
                        ? _buildPunchHoleCamera(config)
                        : _buildDynamicIsland(config),
              );
            }(),
          ],


          // Side buttons
          if (!isLandscape) _buildSideButtons(config),
        ],
      ),
    );
  }

  Widget _buildStatusBar(DeviceConfig config, bool isLandscape) {
    final isSamsung = config.isSamsung;

    // Use high-fidelity PNG status bar only when the photo-realistic iPhone
    // frame is active (portrait mode only).
    if (_currentMode.isIphone && !isLandscape) {
      final prefix = _theme == WrapperTheme.light ? 'white' : 'black';
      final barHeight = config.showNotch ? 59.0 : 32.0;
      final iconHeight = config.showNotch ? 28.0 : 16.0;
      final iconTop = config.showNotch ? 22.0 : 8.0;
      return Positioned(
        top: 5,
        left: 0,
        right: 0,
        child: SizedBox(
          height: barHeight,
          child: Stack(
            children: [
              Positioned(
                top: iconTop,
                left: 42,
                child: Image.asset(
                  'assets/images/iphone_status_bar_${prefix}_left.png',
                  package: 'device_wrapper_preview',
                  height: iconHeight,
                  fit: BoxFit.fitHeight,
                ),
              ),
              Positioned(
                top: iconTop,
                right: 32,
                child: Image.asset(
                  'assets/images/iphone_status_bar_${prefix}_right.png',
                  package: 'device_wrapper_preview',
                  height: iconHeight,
                  fit: BoxFit.fitHeight,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final now = DateTime.now();
    final timeString =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        height: isLandscape ? 24 : (config.showNotch ? 54 : 32),
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: isLandscape ? 4 : 8,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left side - Time (for iPhone) or nothing (for Samsung)
            if (!isSamsung)
              Padding(
                padding: EdgeInsets.only(top: config.showNotch ? 10 : 0),
                child: Text(
                  timeString,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              const SizedBox(width: 50),

            // Right side - Icons
            Padding(
              padding: EdgeInsets.only(top: config.showNotch ? 10 : 0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Signal bars
                  _buildSignalBars(),
                  const SizedBox(width: 4),
                  // WiFi
                  _buildWifiIcon(),
                  const SizedBox(width: 4),
                  // Battery
                  _buildBatteryIcon(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignalBars() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(4, (index) {
        return Container(
          width: 3,
          height: 4.0 + (index * 2.5),
          margin: const EdgeInsets.only(right: 1),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(1),
          ),
        );
      }),
    );
  }

  Widget _buildWifiIcon() {
    return const Icon(
      Icons.wifi,
      color: Colors.black,
      size: 15,
    );
  }

  Widget _buildBatteryIcon() {
    return Container(
      width: 22,
      height: 11,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black, width: 1),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 1,
            top: 1,
            bottom: 1,
            right: 4,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          Positioned(
            right: -3,
            top: 3,
            child: Container(
              width: 2,
              height: 5,
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.horizontal(
                  right: Radius.circular(1),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopFrame(DeviceConfig config) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Screen
        Container(
          width: config.width + (config.borderWidth * 2),
          height: config.height + (config.borderWidth * 2),
          decoration: BoxDecoration(
            color: config.borderColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(config.borderRadius),
              topRight: Radius.circular(config.borderRadius),
            ),
            boxShadow: config.shadows,
          ),
          child: Stack(
            children: [
              // Screen content
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(config.borderWidth),
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(
                          config.borderRadius - config.borderWidth),
                      topRight: Radius.circular(
                          config.borderRadius - config.borderWidth),
                    ),
                    child: Container(
                      color: config.backgroundColor,
                      child: MediaQuery(
                        data: MediaQueryData(
                          size: Size(config.width, config.height),
                          devicePixelRatio: config.devicePixelRatio,
                        ),
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
              ),
              // Camera notch for MacBook
              if (config.showNotch)
                Positioned(
                  top: config.borderWidth - 2,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1a1a2e),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF3a3a4e),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Laptop hinge
        Container(
          width: config.width + (config.borderWidth * 2) + 20,
          height: 10,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                config.borderColor,
                config.borderColor.withValues(alpha: 0.8),
              ],
            ),
          ),
        ),
        // Laptop base
        Container(
          width: config.width + (config.borderWidth * 2) + 40,
          height: 20,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                config.borderColor.withValues(alpha: 0.9),
                config.borderColor.withValues(alpha: 0.7),
              ],
            ),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: 80,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWatchFrame(DeviceConfig config) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Top band
        Container(
          width: config.width * 0.6,
          height: 40,
          decoration: const BoxDecoration(
            color: Color(0xFF3a3a3a),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFF2a2a2a),
                Color(0xFF3a3a3a),
                Color(0xFF2a2a2a),
              ],
            ),
          ),
        ),
        // Watch body
        Container(
          width: config.width + (config.borderWidth * 2),
          height: config.height + (config.borderWidth * 2),
          decoration: BoxDecoration(
            color: config.borderColor,
            borderRadius: BorderRadius.circular(config.borderRadius),
            boxShadow: config.shadows,
            border: Border.all(
              color: const Color(0xFF4a4a4a),
              width: 1,
            ),
          ),
          child: Stack(
            children: [
              // Screen content
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(config.borderWidth),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      config.borderRadius - config.borderWidth,
                    ),
                    child: Container(
                      color: Colors.black,
                      child: MediaQuery(
                        data: MediaQueryData(
                          size: Size(config.width, config.height),
                          devicePixelRatio: config.devicePixelRatio,
                        ),
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
              ),
              // Digital Crown
              Positioned(
                right: -6,
                top: config.height * 0.3,
                child: Container(
                  width: 8,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4a4a4a),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 2,
                        offset: const Offset(1, 0),
                      ),
                    ],
                  ),
                ),
              ),
              // Side button
              Positioned(
                right: -5,
                top: config.height * 0.5,
                child: Container(
                  width: 6,
                  height: 20,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3a3a3a),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Bottom band
        Container(
          width: config.width * 0.6,
          height: 40,
          decoration: const BoxDecoration(
            color: Color(0xFF3a3a3a),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFF2a2a2a),
                Color(0xFF3a3a3a),
                Color(0xFF2a2a2a),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Build screen only mode (without device frame)
  Widget _buildScreenOnly(DeviceConfig config) {
    final isLandscape = _orientation == DeviceOrientation.landscape &&
        !config.isDesktop &&
        !config.isWatch;

    double width = config.width;
    double height = config.height;

    if (isLandscape) {
      final temp = width;
      width = height;
      height = temp;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: MediaQuery(
          data: MediaQueryData(
            size: Size(width, height),
            devicePixelRatio: config.devicePixelRatio,
            padding: const EdgeInsets.only(
              top: 24.0,
              bottom: 0.0,
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }

  /// Dynamic Island style notch for iPhone
  Widget _buildDynamicIsland(DeviceConfig config) {
    return Center(
      child: Container(
        width: 126,
        height: 37,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(width: 8),
            // Front camera
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: const Color(0xFF1a1a2e),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF3a3a4e),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2563eb),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  /// Punch hole camera style for Samsung phones
  Widget _buildPunchHoleCamera(DeviceConfig config) {
    return Center(
      child: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: const Color(0xFF0a0a0a),
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF2a2a2e),
            width: 1.5,
          ),
        ),
        child: Center(
          child: Container(
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: Color(0xFF1a1a3e),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeIndicator(DeviceConfig config) {
    return Center(
      child: Container(
        width: _currentMode.isPhone ? 134 : 180,
        height: 5,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }

  Widget _buildSideButtons(DeviceConfig config) {
    const buttonColor = Color(0xFF2a2a2e);

    return Stack(
      children: [
        // Power button (right side)
        Positioned(
          right: -2,
          top: config.height * 0.22,
          child: Container(
            width: 3,
            height: 80,
            decoration: BoxDecoration(
              color: buttonColor,
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(2),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 2,
                  offset: const Offset(1, 0),
                ),
              ],
            ),
          ),
        ),
        // Action button (left side, top)
        Positioned(
          left: -2,
          top: config.height * 0.15,
          child: Container(
            width: 3,
            height: 32,
            decoration: BoxDecoration(
              color: buttonColor,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(2),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 2,
                  offset: const Offset(-1, 0),
                ),
              ],
            ),
          ),
        ),
        // Volume buttons (left side)
        Positioned(
          left: -2,
          top: config.height * 0.22,
          child: Column(
            children: [
              // Volume Up
              Container(
                width: 3,
                height: 45,
                decoration: BoxDecoration(
                  color: buttonColor,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 2,
                      offset: const Offset(-1, 0),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Volume Down
              Container(
                width: 3,
                height: 45,
                decoration: BoxDecoration(
                  color: buttonColor,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 2,
                      offset: const Offset(-1, 0),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color get _sidebarBackgroundColor {
    return _theme == WrapperTheme.light
        ? Colors.white.withValues(alpha: 0.94)
        : const Color(0xFF222222).withValues(alpha: 0.94);
  }

  Widget _buildSidebarToggleButton() {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => setState(() => _isSidebarOpen = true),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _sidebarBackgroundColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _borderColor, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.tune, size: 16, color: _foregroundColor),
              const SizedBox(width: 6),
              Text(
                'Options',
                style: TextStyle(
                  color: _foregroundColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRightSidebar() {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: _sidebarBackgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 10, 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _buttonBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.tune_rounded,
                      size: 14, color: _foregroundColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Preview Controls',
                    style: TextStyle(
                      color: _foregroundColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                    ),
                  ),
                ),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => setState(() => _isSidebarOpen = false),
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: _buttonBackgroundColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: _foregroundColor.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: _borderColor),
          // Scrollable options
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.showDeviceSelector) ...[
                    _buildSidebarSectionTitle('Device'),
                    const SizedBox(height: 8),
                    _buildSidebarDeviceSelector(),
                    const SizedBox(height: 16),
                  ],
                  if (_hasDisplayOptions) ...[
                    _buildSidebarSectionTitle('Display'),
                    const SizedBox(height: 6),
                    if (widget.showFrameToggle)
                      _buildSidebarToggleRow(
                        icon: Icons.smartphone_rounded,
                        label: 'Device Frame',
                        value: !_isScreenOnly,
                        onTap: _toggleScreenOnly,
                      ),
                    if (widget.showOrientationToggle)
                      _buildSidebarToggleRow(
                        icon: Icons.screen_rotation_rounded,
                        label: 'Landscape',
                        value: _orientation == DeviceOrientation.landscape,
                        onTap: _toggleOrientation,
                      ),
                    if (widget.showThemeToggle)
                      _buildSidebarToggleRow(
                        icon: Icons.dark_mode_outlined,
                        label: 'Dark Mode',
                        value: _theme == WrapperTheme.dark,
                        onTap: _toggleTheme,
                      ),
                    if (widget.showStatusBarToggle)
                      _buildSidebarToggleRow(
                        icon: Icons.signal_cellular_alt_rounded,
                        label: 'Status Bar',
                        value: _showStatusBar,
                        onTap: () =>
                            setState(() => _showStatusBar = !_showStatusBar),
                      ),
                    if (widget.showNotchToggle && !_isScreenOnly)
                      _buildSidebarToggleRow(
                        icon: Icons.camera_front_outlined,
                        label: 'Notch / Camera',
                        value: _currentConfig.showNotch,
                        onTap: () => setState(() {
                          _showNotchOverride = !_currentConfig.showNotch;
                        }),
                      ),
                    if (widget.showHomeIndicatorToggle && !_isScreenOnly)
                      _buildSidebarToggleRow(
                        icon: Icons.horizontal_rule_rounded,
                        label: 'Home Indicator',
                        value: _currentConfig.showHomeIndicator,
                        onTap: () => setState(() {
                          _showHomeIndicatorOverride =
                              !_currentConfig.showHomeIndicator;
                        }),
                      ),
                    const SizedBox(height: 16),
                  ],
                  if (widget.showScreenshotButton ||
                      widget.showHideWrapperButton) ...[
                    _buildSidebarSectionTitle('Actions'),
                    const SizedBox(height: 8),
                    if (widget.showScreenshotButton)
                      _buildSidebarActionButton(
                        icon: Icons.download_rounded,
                        label: 'Download Screenshot',
                        isPrimary: true,
                        onTap: _takeScreenshot,
                      ),
                    if (widget.showScreenshotButton &&
                        widget.showHideWrapperButton)
                      const SizedBox(height: 8),
                    if (widget.showHideWrapperButton)
                      _buildSidebarActionButton(
                        icon: Icons.visibility_off_outlined,
                        label: 'Hide Wrapper',
                        onTap: _toggleWrapper,
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        color: _foregroundColor.withValues(alpha: 0.5),
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
    );
  }

  IconData _deviceIconFor(DeviceMode mode) {
    if (mode.isWatch) return Icons.watch_outlined;
    if (mode.isDesktop) return Icons.laptop_mac_rounded;
    if (mode.isTablet) return Icons.tablet_mac_rounded;
    if (mode.isIphone) return Icons.phone_iphone_rounded;
    return Icons.phone_android_rounded;
  }

  List<MapEntry<String, List<DeviceMode>>> get _deviceCategories {
    const raw = [
      MapEntry('iPhone', [
        DeviceMode.iphone17ProMax,
        DeviceMode.iphone17Pro,
        DeviceMode.iphone17,
        DeviceMode.iphone16ProMax,
        DeviceMode.iphone16Pro,
        DeviceMode.iphone16Plus,
        DeviceMode.iphone16,
      ]),
      MapEntry('Galaxy', [
        DeviceMode.galaxyS26Ultra,
        DeviceMode.galaxyS26Plus,
        DeviceMode.galaxyS26,
        DeviceMode.galaxyS25Ultra,
        DeviceMode.galaxyS25,
      ]),
      MapEntry('Pixel', [
        DeviceMode.pixel10ProXL,
        DeviceMode.pixel10Pro,
        DeviceMode.pixel10,
        DeviceMode.pixel9a,
      ]),
      MapEntry('Fold', [
        DeviceMode.galaxyZFold6,
        DeviceMode.galaxyZFlip6,
        DeviceMode.pixel9ProFold,
      ]),
      MapEntry('More', [
        DeviceMode.ipad,
        DeviceMode.samsungTablet,
        DeviceMode.macbook,
        DeviceMode.surface,
        DeviceMode.appleWatch,
      ]),
    ];

    if (widget.availableDevices == null) return raw;
    return raw
        .map((entry) => MapEntry(
              entry.key,
              entry.value
                  .where((m) => widget.availableDevices!.contains(m))
                  .toList(),
            ))
        .where((entry) => entry.value.isNotEmpty)
        .toList();
  }

  Widget _buildSidebarDeviceSelector() {
    final activeMode = _isScreenOnly ? _lastDeviceMode : _currentMode;
    final activeConfig = _getConfigForMode(activeMode);
    final categories = _deviceCategories;
    final safeTabIndex = categories.isEmpty
        ? 0
        : _selectedDeviceTabIndex.clamp(0, categories.length - 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Active device summary card
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => setState(
                () => _isDevicePickerExpanded = !_isDevicePickerExpanded),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              decoration: BoxDecoration(
                color: _isDevicePickerExpanded
                    ? _activeButtonBackgroundColor
                    : _buttonBackgroundColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isDevicePickerExpanded
                      ? _foregroundColor.withValues(alpha: 0.3)
                      : _borderColor,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: _theme == WrapperTheme.light
                          ? Colors.white
                          : Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _deviceIconFor(activeMode),
                      size: 16,
                      color: _foregroundColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activeMode.displayName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _foregroundColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '${activeConfig.width.toInt()} × ${activeConfig.height.toInt()}',
                          style: TextStyle(
                            color: _foregroundColor.withValues(alpha: 0.55),
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _isDevicePickerExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: _foregroundColor.withValues(alpha: 0.7),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Expandable categorized device picker
        if (_isDevicePickerExpanded && categories.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _theme == WrapperTheme.light
                  ? Colors.black.withValues(alpha: 0.03)
                  : Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _borderColor, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Brand / category tabs (single line horizontal scroll, hidden scrollbar)
                ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    scrollbars: false,
                    dragDevices: {
                      ui.PointerDeviceKind.touch,
                      ui.PointerDeviceKind.mouse,
                      ui.PointerDeviceKind.trackpad,
                    },
                  ),
                  child: SingleChildScrollView(
                    controller: _deviceTabScrollController,
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(categories.length, (index) {
                        final isTabSelected = index == safeTabIndex;
                        return Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: () => setState(
                                  () => _selectedDeviceTabIndex = index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isTabSelected
                                      ? (_theme == WrapperTheme.light
                                          ? const Color(0xFF222222)
                                          : Colors.white)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  categories[index].key,
                                  style: TextStyle(
                                    color: isTabSelected
                                        ? (_theme == WrapperTheme.light
                                            ? Colors.white
                                            : const Color(0xFF1A1A1A))
                                        : _foregroundColor
                                            .withValues(alpha: 0.65),
                                    fontSize: 10.5,
                                    fontWeight: isTabSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Container(height: 1, color: _borderColor),
                const SizedBox(height: 6),
                // Devices in selected category
                ...categories[safeTabIndex].value.map((mode) {
                  final isSelected = activeMode == mode;
                  final cfg = _getConfigForMode(mode);
                  return MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        _selectDevice(mode);
                        setState(() => _isDevicePickerExpanded = false);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        margin: const EdgeInsets.only(bottom: 2),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _activeButtonBackgroundColor
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                mode.displayName,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: isSelected
                                      ? _foregroundColor
                                      : _foregroundColor.withValues(alpha: 0.8),
                                  fontSize: 11.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                            Text(
                              '${cfg.width.toInt()}×${cfg.height.toInt()}',
                              style: TextStyle(
                                color: _foregroundColor.withValues(alpha: 0.45),
                                fontSize: 10,
                              ),
                            ),
                            if (isSelected) ...[
                              const SizedBox(width: 6),
                              Icon(Icons.check_rounded,
                                  size: 13, color: _foregroundColor),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ],
    );
  }

  bool get _hasDisplayOptions =>
      widget.showFrameToggle ||
      widget.showOrientationToggle ||
      widget.showThemeToggle ||
      widget.showStatusBarToggle ||
      widget.showNotchToggle ||
      widget.showHomeIndicatorToggle;

  Widget _buildSidebarToggleRow({
    required IconData icon,
    required String label,
    required bool value,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Icon(
                icon,
                size: 15,
                color: _foregroundColor.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: _foregroundColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 34,
                height: 19,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: value
                      ? (_theme == WrapperTheme.light
                          ? const Color(0xFF222222)
                          : Colors.white)
                      : _buttonBackgroundColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: value ? Colors.transparent : _borderColor,
                    width: 1,
                  ),
                ),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 180),
                  alignment:
                      value ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: value
                          ? (_theme == WrapperTheme.light
                              ? Colors.white
                              : const Color(0xFF1A1A1A))
                          : _foregroundColor.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    final bgColor = isPrimary
        ? (_theme == WrapperTheme.light
            ? const Color(0xFF222222)
            : Colors.white)
        : _buttonBackgroundColor;
    final fgColor = isPrimary
        ? (_theme == WrapperTheme.light
            ? Colors.white
            : const Color(0xFF1A1A1A))
        : _foregroundColor;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
            border: isPrimary ? null : Border.all(color: _borderColor, width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: fgColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: fgColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}