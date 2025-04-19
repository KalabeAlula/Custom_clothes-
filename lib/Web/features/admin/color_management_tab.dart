import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/Provider/color_mapping_provider.dart';
import 'package:custom_ware_clothes/model/color_mapping.dart';
import 'package:custom_ware_clothes/widgets/shared/widgets/color_picker.dart';
import 'package:custom_ware_clothes/widgets/shared/widgets/color_card.dart';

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
                    return ColorCard(
                      colorMapping: mapping,
                      onEdit: () => _editColorMapping(mapping),
                      onDelete: () {
                        ref
                            .read(colorMappingsProvider.notifier)
                            .deleteColorMapping(mapping.id);
                      },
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
