import 'dart:ui';

extension ColorExtensions on Color {
  // Fixed: Corrected syntax by removing extra parenthesis and closing substring properly
  String toHex() => '#${value.toRadixString(16).padLeft(8, '0').substring(2)}';

  String toHexWithoutAlpha() =>
      '#${value.toRadixString(16).padLeft(6, '0').substring(2)}';

  String toHexWithAlpha() =>
      '#${value.toRadixString(16).padLeft(8, '0').substring(2)}';

  // Static method to convert hex string to Color
  Color hexToColor(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 6 || hex.length == 7) {
      buffer.write('ff'); // Default alpha if not provided
    }
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  // Instance method to convert this Color to hex (similar to toHex)
  String colorToHex(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0').substring(2)}';
  }
}
