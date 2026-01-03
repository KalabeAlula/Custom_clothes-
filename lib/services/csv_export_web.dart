// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:convert';

/// Downloads CSV content as a file in web browsers
void downloadCsvWeb(String csvContent, String filename) {
  final bytes = utf8.encode(csvContent);
  final blob = html.Blob([bytes], 'text/csv;charset=utf-8');
  final url = html.Url.createObjectUrlFromBlob(blob);

  final anchor =
      html.AnchorElement()
        ..href = url
        ..download = filename
        ..style.display = 'none';

  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();

  html.Url.revokeObjectUrl(url);
}

/// Stub for native platforms (not used on web)
Future<bool> downloadCsvNative(String csvContent, String filename) async {
  return false;
}
