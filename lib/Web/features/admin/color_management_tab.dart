import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';

// Model for custom color mapping
class ColorMapping {
  final int id;
  final int colorValue;
  final String colorName;

  ColorMapping({
    required this.id,
    required this.colorValue,
    required this.colorName,
  });

  factory ColorMapping.fromJson(Map<String, dynamic> json) {
    return ColorMapping(
      id: json['id'] as int,
      colorValue: json['color_value'] as int,
      colorName: json['color_name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'color_value': colorValue, 'color_name': colorName};
  }

  Color get color => Color(colorValue);
}

// Provider to manage color mappings
final colorMappingsProvider = StateNotifierProvider<
  ColorMappingsNotifier,
  AsyncValue<List<ColorMapping>>
>((ref) {
  return ColorMappingsNotifier();
});

class ColorMappingsNotifier
    extends StateNotifier<AsyncValue<List<ColorMapping>>> {
  ColorMappingsNotifier() : super(const AsyncValue.loading()) {
    loadColorMappings();
  }

  final supabase = Supabase.instance.client;

  Future<void> loadColorMappings() async {
    try {
      state = const AsyncValue.loading();

      // Just query the table - in Supabase, we've created the table directly
      final response = await supabase
          .from('color_mappings')
          .select()
          .order('id');

      final List<ColorMapping> mappings =
          (response as List)
              .map((item) => ColorMapping.fromJson(item))
              .toList();

      state = AsyncValue.data(mappings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addColorMapping(int colorValue, String colorName) async {
    try {
      // Insert the new color mapping
      final response =
          await supabase
              .from('color_mappings')
              .insert({'color_value': colorValue, 'color_name': colorName})
              .select()
              .single();

      // Update the state with the new mapping
      final newMapping = ColorMapping.fromJson(response);
      final currentMappings = state.valueOrNull ?? [];
      state = AsyncValue.data([...currentMappings, newMapping]);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateColorMapping(
    int id,
    int colorValue,
    String colorName,
  ) async {
    try {
      // Update the color mapping
      await supabase
          .from('color_mappings')
          .update({'color_value': colorValue, 'color_name': colorName})
          .eq('id', id);

      // Update the state
      final currentMappings = state.valueOrNull ?? [];
      final updatedMappings =
          currentMappings.map((mapping) {
            if (mapping.id == id) {
              return ColorMapping(
                id: id,
                colorValue: colorValue,
                colorName: colorName,
              );
            }
            return mapping;
          }).toList();

      state = AsyncValue.data(updatedMappings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteColorMapping(int id) async {
    try {
      // Delete the color mapping
      await supabase.from('color_mappings').delete().eq('id', id);

      // Update the state
      final currentMappings = state.valueOrNull ?? [];
      final updatedMappings =
          currentMappings.where((mapping) => mapping.id != id).toList();
      state = AsyncValue.data(updatedMappings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

class ColorManagementTab extends ConsumerStatefulWidget {
  const ColorManagementTab({Key? key}) : super(key: key);

  @override
  ConsumerState<ColorManagementTab> createState() => _ColorManagementTabState();
}

class _ColorManagementTabState extends ConsumerState<ColorManagementTab> {
  final _colorNameController = TextEditingController();
  Color _selectedColor = Colors.red;
  ColorMapping? _editingMapping;

  @override
  void dispose() {
    _colorNameController.dispose();
    super.dispose();
  }

  void _pickColor() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Pick a color'),
            content: SingleChildScrollView(
              child: ColorPicker(
                onColorChanged: (Color color) {
                  setState(() {
                    _selectedColor = color;
                  });
                },
                pickerColor: _selectedColor,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  void _saveColorMapping() {
    if (_colorNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a color name')),
      );
      return;
    }

    if (_editingMapping == null) {
      // Add new mapping
      ref
          .read(colorMappingsProvider.notifier)
          .addColorMapping(
            _selectedColor.value,
            _colorNameController.text.trim(),
          );
    } else {
      // Update existing mapping
      ref
          .read(colorMappingsProvider.notifier)
          .updateColorMapping(
            _editingMapping!.id,
            _selectedColor.value,
            _colorNameController.text.trim(),
          );
    }

    // Reset form
    setState(() {
      _colorNameController.clear();
      _selectedColor = Colors.red;
      _editingMapping = null;
    });
  }

  void _editColorMapping(ColorMapping mapping) {
    setState(() {
      _editingMapping = mapping;
      _colorNameController.text = mapping.colorName;
      _selectedColor = mapping.color;
    });
  }

  void _cancelEdit() {
    setState(() {
      _editingMapping = null;
      _colorNameController.clear();
      _selectedColor = Colors.red;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorMappingsAsync = ref.watch(colorMappingsProvider);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Color Management',
            style: GoogleFonts.oswald(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Define custom colors that will be displayed throughout the app',
            style: TextStyle(color: Colors.grey[300]),
          ),
          const SizedBox(height: 24),

          // Color form
          Card(
            color: Colors.grey[850],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _editingMapping == null ? 'Add New Color' : 'Edit Color',
                    style: GoogleFonts.oswald(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Color preview
                      GestureDetector(
                        onTap: _pickColor,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: _selectedColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white, width: 1),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.colorize,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Color name input
                      Expanded(
                        child: TextField(
                          controller: _colorNameController,
                          decoration: const InputDecoration(
                            labelText: 'Color Name',
                            hintText: 'e.g., Royal Blue, Deep Crimson',
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white10,
                          ),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (_editingMapping != null)
                        TextButton(
                          onPressed: _cancelEdit,
                          child: const Text('Cancel'),
                        ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _saveColorMapping,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                        child: Text(
                          _editingMapping == null
                              ? 'Add Color'
                              : 'Update Color',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Color list
          Expanded(
            child: colorMappingsAsync.when(
              data: (colorMappings) {
                if (colorMappings.isEmpty) {
                  return Center(
                    child: Text(
                      'No custom colors defined yet',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: colorMappings.length,
                  itemBuilder: (context, index) {
                    final mapping = colorMappings[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      color: Colors.grey[800],
                      child: ListTile(
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: mapping.color,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.white, width: 1),
                          ),
                        ),
                        title: Text(
                          mapping.colorName,
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          '#${mapping.color.value.toRadixString(16).substring(2).toUpperCase()}',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _editColorMapping(mapping),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                ref
                                    .read(colorMappingsProvider.notifier)
                                    .deleteColorMapping(mapping.id);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error:
                  (error, stack) => Center(
                    child: Text(
                      'Error loading color mappings: $error',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

// Simple color picker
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
    // Normally we would use color[shade] but that's not available for all colors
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
