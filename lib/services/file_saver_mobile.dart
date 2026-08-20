import 'dart:io';

Future<String?> saveFileImpl(List<int> bytes, String fileName) async {
  // 1. Android device Downloads directory (/storage/emulated/0/Download)
  if (Platform.isAndroid) {
    final downloadDir = Directory('/storage/emulated/0/Download');
    if (await downloadDir.exists()) {
      final file = File('${downloadDir.path}/$fileName');
      await file.writeAsBytes(bytes);
      return file.path;
    }
  }

  // 2. Desktop (Windows / macOS / Linux) Downloads directory
  if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
    final userProfile = Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];
    if (userProfile != null) {
      final downloads = Directory('$userProfile/Downloads');
      if (await downloads.exists()) {
        final file = File('${downloads.path}/$fileName');
        await file.writeAsBytes(bytes);
        return file.path;
      }
    }
  }

  // 3. Fallback temporary directory
  final baseDir = Directory.systemTemp;
  final file = File('${baseDir.path}/$fileName');
  await file.writeAsBytes(bytes);
  return file.path;
}
