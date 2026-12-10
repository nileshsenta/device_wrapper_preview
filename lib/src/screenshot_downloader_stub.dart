import 'dart:typed_data';

/// Stub implementation when neither dart:html nor dart:io is available.
Future<String?> downloadScreenshot(Uint8List bytes, String filename) async {
  return null;
}
