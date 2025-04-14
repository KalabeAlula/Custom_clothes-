import 'dart:io';
import 'dart:typed_data';
import 'package:custom_ware_clothes/Provider/Product_provider.dart';
import 'package:custom_ware_clothes/Provider/category_providers.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/model/product.dart' as custom;

import 'package:custom_ware_clothes/model/productVarinat.dart' as custom;
import 'package:custom_ware_clothes/widgets/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ProductTab extends ConsumerStatefulWidget {
  const ProductTab({super.key});

  @override
  _ProductTabState createState() => _ProductTabState();
}

class _ProductTabState extends ConsumerState<ProductTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  String? _selectedCategory;
  File? _imageFile;
  Uint8List? _imageBytes;
  String? _imageUrl;
  List<Color> _colors = [];
  List<String> _sizes = [];
  bool _isHat = false;
  bool _isLoading = false;

  final List<String> _defaultSizes = ['S', 'M', 'L', 'XL'];
  final List<String> _hatSizes = ['One Size'];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final fileName =
          '${_nameController.text.toLowerCase().replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final supabase = Supabase.instance.client;

      try {
        if (kIsWeb) {
          final bytes = await pickedFile.readAsBytes();
          setState(() => _imageBytes = bytes);
          await supabase.storage
              .from('product-images')
              .uploadBinary(
                fileName,
                bytes,
                fileOptions: const FileOptions(contentType: 'image/jpeg'),
              );
          final publicUrl = supabase.storage
              .from('product-images')
              .getPublicUrl(fileName);
          setState(() => _imageUrl = publicUrl);
        } else {
          setState(() => _imageFile = File(pickedFile.path));
          await supabase.storage
              .from('product-images')
              .upload(fileName, _imageFile!);
          final publicUrl = supabase.storage
              .from('product-images')
              .getPublicUrl(fileName);
          setState(() => _imageUrl = publicUrl);
        }
      } catch (e) {
        String errorMessage = 'Error uploading image: $e';
        if (e is StorageException) errorMessage = 'Upload failed: ${e.message}';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    }
  }

  void _addColor(Color color) {
    if (!_colors.contains(color)) setState(() => _colors.add(color));
  }

  void _removeColor(Color color) => setState(() => _colors.remove(color));

  void _addSize(String size) {
    if (!_sizes.contains(size)) setState(() => _sizes.add(size));
  }

  void _removeSize(String size) => setState(() => _sizes.remove(size));

  Future<void> _submitProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imageUrl == null || _colors.isEmpty || _sizes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields (image, colors, sizes)'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final productViewModel = ref.read(productViewModelProvider);
    final productVariantViewModel = ref.read(productVariantViewModelProvider);
    final product = custom.Product.create(
      name: _nameController.text,
      availableColors: _colors,
      description: _descriptionController.text,
      price: double.parse(_priceController.text),
      sizes: _sizes,
      imageUrl: _imageUrl!,
      category: _selectedCategory,
      stockQuantity: int.parse(_quantityController.text),
    );

    try {
      final createdProduct = await productViewModel.createProduct(product);
      if (createdProduct == null) throw Exception('Failed to create product');

      final stockPerVariant =
          (product.stockQuantity ?? 0) ~/ (_colors.length * _sizes.length);
      for (var color in _colors) {
        for (var size in _sizes) {
          final variant = custom.ProductVariant(
            id: 0, // Temporary; Supabase will assign
            productId: createdProduct.id,
            color: color,
            size: size,
            stockQuantity: stockPerVariant,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          final createdVariant = await productVariantViewModel
              .createProductVariant(variant);
          if (createdVariant == null)
            throw Exception('Failed to create variant for $color-$size');
        }
      }

      setState(() {
        _isLoading = false;
        _nameController.clear();
        _descriptionController.clear();
        _priceController.clear();
        _quantityController.clear();
        _selectedCategory = null;
        _imageFile = null;
        _imageBytes = null;
        _imageUrl = null;
        _colors.clear();
        _sizes.clear();
        _isHat = false;
      });

      ref.refresh(productListProvider); // Refresh product list
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product and variants created successfully'),
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        color: Colors.grey[850],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                _buildTextField(_nameController, 'Product Name'),
                _buildTextField(
                  _descriptionController,
                  'Description',
                  maxLines: 3,
                ),
                _buildTextField(
                  _priceController,
                  'Price',
                  keyboardType: TextInputType.number,
                ),
                _buildTextField(
                  _quantityController,
                  'Total Quantity',
                  keyboardType: TextInputType.number,
                ),
                _buildDropdown(),
                const SizedBox(height: 16),
                _buildImageUploadSection(),
                const SizedBox(height: 16),
                _buildColorSection(),
                const SizedBox(height: 16),
                _buildSizeSection(),
                const SizedBox(height: 24),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _submitProduct,
                      child: Text(
                        'Add Product',
                        style: GoogleFonts.oswald(fontSize: 18),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.oswald(color: Colors.grey),
          filled: true,
          fillColor: Colors.black,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        validator:
            (value) => (value == null || value.isEmpty) ? 'Enter $label' : null,
      ),
    );
  }

  Widget _buildDropdown() {
    return ref
        .watch(categoryListProvider)
        .when(
          data: (categories) {
            return DropdownButtonFormField<String>(
              value: _selectedCategory,
              items:
                  categories
                      .map(
                        (category) => DropdownMenuItem(
                          value: category.name,
                          child: Text(
                            category.name,
                            style: GoogleFonts.oswald(color: Colors.white),
                          ),
                        ),
                      )
                      .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value;
                  _isHat =
                      value == 'Accessories' &&
                      _nameController.text.toLowerCase().contains('hat');
                  _sizes =
                      _isHat ? List.from(_hatSizes) : List.from(_defaultSizes);
                });
              },
              decoration: InputDecoration(
                labelText: 'Category',
                labelStyle: GoogleFonts.oswald(color: Colors.grey),
                filled: true,
                fillColor: Colors.black,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              dropdownColor: Colors.grey[900],
              validator: (value) => value == null ? 'Select a category' : null,
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error:
              (error, stack) => Text(
                'Error: $error',
                style: const TextStyle(color: Colors.white),
              ),
        );
  }

  Widget _buildImageUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Image',
          style: GoogleFonts.oswald(color: Colors.white, fontSize: 18),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ElevatedButton(
              onPressed: _pickImage,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
              child: Text('Upload', style: GoogleFonts.oswald()),
            ),
            const SizedBox(width: 12),
            if (_imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child:
                    kIsWeb && _imageBytes != null
                        ? Image.memory(
                          _imageBytes!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        )
                        : Image.network(
                          _imageUrl!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (_, __, ___) => const Icon(
                                Icons.error,
                                color: Colors.red,
                                size: 60,
                              ),
                        ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildColorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Colors',
          style: GoogleFonts.oswald(color: Colors.white, fontSize: 18),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children:
              _colors
                  .map(
                    (color) => Chip(
                      backgroundColor: Colors.grey[800],
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            color.toHex(),
                            style: GoogleFonts.oswald(color: Colors.white),
                          ),
                        ],
                      ),
                      deleteIcon: const Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.white,
                      ),
                      onDeleted: () => _removeColor(color),
                    ),
                  )
                  .toList(),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () async {
            final pickedColor = await _showColorPickerDialog(context);
            if (pickedColor != null) _addColor(pickedColor);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
          ),
          child: Text('Add Color', style: GoogleFonts.oswald()),
        ),
      ],
    );
  }

  Widget _buildSizeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sizes',
          style: GoogleFonts.oswald(color: Colors.white, fontSize: 18),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children:
              _sizes
                  .map(
                    (size) => Chip(
                      label: Text(
                        size,
                        style: GoogleFonts.oswald(color: Colors.white),
                      ),
                      backgroundColor: Colors.grey[800],
                      deleteIcon:
                          !_isHat
                              ? const Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.white,
                              )
                              : null,
                      onDeleted: !_isHat ? () => _removeSize(size) : null,
                    ),
                  )
                  .toList(),
        ),
        if (!_isHat) ...[
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () async {
              final newSize = await _showSizeInputDialog(context);
              if (newSize != null) _addSize(newSize);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
            ),
            child: Text('Add Size', style: GoogleFonts.oswald()),
          ),
        ],
      ],
    );
  }

  Future<Color?> _showColorPickerDialog(BuildContext context) async {
    Color selectedColor = Colors.white;
    return await showDialog<Color>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Pick a Color', style: GoogleFonts.oswald()),
            content: SingleChildScrollView(
              child: BlockPicker(
                pickerColor: selectedColor,
                onColorChanged: (color) => selectedColor = color,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: GoogleFonts.oswald()),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, selectedColor),
                child: Text('Select', style: GoogleFonts.oswald()),
              ),
            ],
          ),
    );
  }

  Future<String?> _showSizeInputDialog(BuildContext context) async {
    final controller = TextEditingController();
    return await showDialog<String>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Add Size', style: GoogleFonts.oswald()),
            content: TextField(
              controller: controller,
              decoration: const InputDecoration(hintText: 'Enter size'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: GoogleFonts.oswald()),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, controller.text),
                child: Text('Add', style: GoogleFonts.oswald()),
              ),
            ],
          ),
    );
  }
}
