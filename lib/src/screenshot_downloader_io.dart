import 'dart:io';
import 'dart:typed_data';

/// Saves the PNG bytes to the user's Downloads directory on desktop platforms.
Future<String?> downloadScreenshot(Uint8List bytes, String filename) async {
  Directory? targetDir;

  if (Platform.isWindows) {
    final userProfile = Platform.environment['USERPROFILE'];
    if (userProfile != null && userProfile.isNotEmpty) {
      final downloads = Directory('$userProfile\\Downloads');
      if (downloads.existsSync()) {
        targetDir = downloads;
      }
    }
  } else if (Platform.isMacOS || Platform.isLinux) {
    final home = Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      final downloads = Directory('$home/Downloads');
      if (downloads.existsSync()) {
        targetDir = downloads;
      }
    }
  }

  targetDir ??= Directory.systemTemp;
  final separator = Platform.pathSeparator;
  final filePath = '${targetDir.path}$separator$filename';
  final file = File(filePath);
  await file.writeAsBytes(bytes, flush: true);
  return filePath;
}
