import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import 'file_saver_stub.dart'
    if (dart.library.js_interop) 'file_saver_web.dart'
    if (dart.library.io) 'file_saver_mobile.dart';

class FileSaverService {
  /// Save raw bytes to device Downloads folder (Android, Windows, macOS, Linux, Web)
  static Future<String?> saveToDownloads({
    required List<int> bytes,
    required String fileName,
  }) async {
    try {
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final nameWithoutExt = fileName.contains('.')
          ? fileName.substring(0, fileName.lastIndexOf('.'))
          : fileName;
      final ext = fileName.contains('.')
          ? fileName.substring(fileName.lastIndexOf('.'))
          : '';
      
      final finalFileName = '${nameWithoutExt}_$timestamp$ext';

      return await saveFileImpl(bytes, finalFileName);
    } catch (e) {
      debugPrint('Save File Error: $e');
      return null;
    }
  }
}
