import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/Provider/color_mapping_provider.dart';
import 'package:custom_ware_clothes/model/color_mapping.dart';
import 'package:custom_ware_clothes/widgets/shared/widgets/color_picker.dart';
import 'package:custom_ware_clothes/widgets/shared/widgets/color_card.dart';

class ColorManagementTab extends ConsumerStatefulWidget {
  const ColorManagementTab({super.key});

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

  void _pickColor() async {
    Color? pickedColor = _selectedColor;

    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.white,
            title: Text(
              'Pick a color',
              style: GoogleFonts.roboto(
                color: Colors.red[200],
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SingleChildScrollView(
              child: ColorPicker(
                onColorChanged: (Color color) {
                  pickedColor = color;
                },
                pickerColor: _selectedColor,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  'Cancel',
                  style: GoogleFonts.roboto(color: Colors.grey[700]),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedColor = pickedColor!;
                  });
                  Navigator.of(context).pop();
                },
                child: Text(
                  'OK',
                  style: GoogleFonts.roboto(color: Colors.red[200]),
                ),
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
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Color Management',
                style: GoogleFonts.roboto(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[200],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Define custom colors that will be displayed throughout the app',
                style: GoogleFonts.roboto(color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),

              // Color form
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _editingMapping == null ? 'Add New Color' : 'Edit Color',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Color preview
                        Column(
                          children: [
                            GestureDetector(
                              onTap: _pickColor,
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: _selectedColor,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.grey[300]!,
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withValues(alpha: 0.3),
                                      spreadRadius: 1,
                                      blurRadius: 3,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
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
                            const SizedBox(height: 4),
                            Text(
                              'Click to pick',
                              style: GoogleFonts.roboto(
                                fontSize: 10,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        // Color name input
                        Expanded(
                          child: TextField(
                            controller: _colorNameController,
                            decoration: InputDecoration(
                              labelText: 'Color Name',
                              labelStyle: GoogleFonts.roboto(
                                color: Colors.grey[700],
                              ),
                              hintText: 'e.g., Royal Blue, Deep Crimson',
                              hintStyle: GoogleFonts.roboto(
                                color: Colors.grey[400],
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Colors.red[200]!,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Colors.grey[300]!,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            style: GoogleFonts.roboto(color: Colors.black87),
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
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.roboto(
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _saveColorMapping,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[200],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            _editingMapping == null
                                ? 'Add Color'
                                : 'Update Color',
                            style: GoogleFonts.roboto(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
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
                          style: GoogleFonts.roboto(color: Colors.grey[600]),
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
                  loading:
                      () => Center(
                        child: CircularProgressIndicator(
                          color: Colors.red[200],
                        ),
                      ),
                  error:
                      (error, stack) => Center(
                        child: Text(
                          'Error loading color mappings: $error',
                          style: GoogleFonts.roboto(color: Colors.red),
                        ),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
