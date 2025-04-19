import 'package:flutter/material.dart';

class ColorPicker extends StatefulWidget {
  final Function(Color) onColorChanged;
  final Color pickerColor;

  const ColorPicker({
    Key? key,
    required this.onColorChanged,
    required this.pickerColor,
  }) : super(key: key);

  @override
  _ColorPickerState createState() => _ColorPickerState();
}

class _ColorPickerState extends State<ColorPicker> {
  late Color currentColor;

  @override
  void initState() {
    super.initState();
    currentColor = widget.pickerColor;
  }

  @override
  Widget build(BuildContext context) {
    // Predefined color options
    final List<Color> colorOptions = [
      Colors.red,
      Colors.pink,
      Colors.purple,
      Colors.deepPurple,
      Colors.indigo,
      Colors.blue,
      Colors.lightBlue,
      Colors.cyan,
      Colors.teal,
      Colors.green,
      Colors.lightGreen,
      Colors.lime,
      Colors.yellow,
      Colors.amber,
      Colors.orange,
      Colors.deepOrange,
      Colors.brown,
      Colors.grey,
      Colors.blueGrey,
      Colors.black,
      Colors.white,
    ];

    // Add shades of each color
    List<Color> allColors = [];
    for (var color in colorOptions) {
      allColors.add(color);
      for (int i = 1; i <= 9; i++) {
        if (color == Colors.black || color == Colors.white) continue;
        try {
          allColors.add(getColorShade(color, i * 100));
        } catch (_) {}
      }
    }

    return SizedBox(
      width: 300,
      height: 300,
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          crossAxisSpacing: 5,
          mainAxisSpacing: 5,
        ),
        itemCount: allColors.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              setState(() {
                currentColor = allColors[index];
              });
              widget.onColorChanged(currentColor);
            },
            child: Container(
              decoration: BoxDecoration(
                color: allColors[index],
                border: Border.all(
                  color:
                      allColors[index] == currentColor
                          ? Colors.white
                          : Colors.transparent,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          );
        },
      ),
    );
  }

  Color getColorShade(Color color, int shade) {
    // This is a simplified version of accessing color shades
    MaterialColor? materialColor;

    if (color == Colors.red) {
      materialColor = Colors.red;
    } else if (color == Colors.pink) {
      materialColor = Colors.pink;
    } else if (color == Colors.purple) {
      materialColor = Colors.purple;
    } else if (color == Colors.deepPurple) {
      materialColor = Colors.deepPurple;
    } else if (color == Colors.indigo) {
      materialColor = Colors.indigo;
    } else if (color == Colors.blue) {
      materialColor = Colors.blue;
    } else if (color == Colors.lightBlue) {
      materialColor = Colors.lightBlue;
    } else if (color == Colors.cyan) {
      materialColor = Colors.cyan;
    } else if (color == Colors.teal) {
      materialColor = Colors.teal;
    } else if (color == Colors.green) {
      materialColor = Colors.green;
    } else if (color == Colors.lightGreen) {
      materialColor = Colors.lightGreen;
    } else if (color == Colors.lime) {
      materialColor = Colors.lime;
    } else if (color == Colors.yellow) {
      materialColor = Colors.yellow;
    } else if (color == Colors.amber) {
      materialColor = Colors.amber;
    } else if (color == Colors.orange) {
      materialColor = Colors.orange;
    } else if (color == Colors.deepOrange) {
      materialColor = Colors.deepOrange;
    } else if (color == Colors.brown) {
      materialColor = Colors.brown;
    } else if (color == Colors.grey) {
      materialColor = Colors.grey;
    } else if (color == Colors.blueGrey) {
      materialColor = Colors.blueGrey;
    } else {
      return color;
    }

    return materialColor[shade] ?? materialColor;
  }
}
