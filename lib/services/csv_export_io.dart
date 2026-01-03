import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Stub for web platform (not used on native)
void downloadCsvWeb(String csvContent, String filename) {
  // Not implemented for native platforms
}

/// Downloads CSV content as a file on native platforms
Future<bool> downloadCsvNative(String csvContent, String filename) async {
  try {
    final directory =
        await getDownloadsDirectory() ??
        await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$filename');
    await file.writeAsString(csvContent);
    return true;
  } catch (e) {
    return false;
  }
}
