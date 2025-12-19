// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

/// Web implementation for URL cleanup
class UrlCleaner {
  static void replaceUrl(String path) {
    html.window.history.replaceState(null, '', path);
  }
}
