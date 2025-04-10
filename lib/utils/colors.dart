import 'dart:ui';

extension ColorExtensions on Color {
  String toHex() => '#${value.toRadixString(16).padLeft(8, '0').substring}(2)}';
  String toHexWithoutAlpha() =>
      '#${value.toRadixString(16).padLeft(6, '0').substring(2)}';
  String toHexWithAlpha() =>
      '#${value.toRadixString(16).padLeft(8, '0').substring(2)}';

  Color hexToColor(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 6 || hex.length == 7) {
      buffer.write('ff');
    }
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  String colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2)}';
  }
}
