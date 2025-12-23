import 'dart:io';
import 'dart:typed_data';
import 'package:custom_ware_clothes/Provider/Product_provider.dart';
import 'package:custom_ware_clothes/Provider/category_providers.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';

import 'package:custom_ware_clothes/model/product.dart' as custom;

import 'package:custom_ware_clothes/model/productVarinat.dart' as custom;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:custom_ware_clothes/Core/image_optimization_service.dart';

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

  final ImageOptimizationService _imageOptimizationService =
      ImageOptimizationService();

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
      // Make sure product name isn't empty for the filename
      if (_nameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a product name first')),
        );
        return;
      }

      final fileName =
          '${_nameController.text.toLowerCase().replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      setState(() => _isLoading = true);

      try {
        String publicUrl;

        if (kIsWeb) {
          final bytes = await pickedFile.readAsBytes();
          setState(() => _imageBytes = bytes);

          // Use enhanced image service to create multiple variants
          publicUrl = await _imageOptimizationService.uploadMultipleVariants(
            bytes,
            fileName,
            'product-images',
          );
        } else {
          final file = File(pickedFile.path);
          setState(() => _imageFile = file);

          // Read bytes for optimization and create variants
          final bytes = await file.readAsBytes();
          publicUrl = await _imageOptimizationService.uploadMultipleVariants(
            bytes,
            fileName,
            'product-images',
          );
        }

        setState(() {
          _imageUrl = publicUrl;
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image optimized and uploaded with 3 size variants'),
          ),
        );
      } catch (e) {
        setState(() => _isLoading = false);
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
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.red[100]!, width: 1),
        ),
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
                    ? Center(
                      child: CircularProgressIndicator(color: Colors.red[200]),
                    )
                    : ElevatedButton(
                      onPressed: _submitProduct,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[200],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        'CREATE PRODUCT',
                        style: GoogleFonts.roboto(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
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
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.roboto(color: Colors.grey[700]),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.red[200]!, width: 2),
            borderRadius: BorderRadius.circular(10),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
            borderRadius: BorderRadius.circular(10),
          ),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          if (label == 'Price' && double.tryParse(value) == null) {
            return 'Please enter a valid price';
          }
          if (label == 'Total Quantity' && int.tryParse(value) == null) {
            return 'Please enter a valid quantity';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDropdown() {
    final categoryAsync = ref.watch(categoryListProvider);
    return categoryAsync.when(
      data: (categories) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: DropdownButtonFormField<String>(
            value: _selectedCategory,
            decoration: InputDecoration(
              labelText: 'Category',
              labelStyle: GoogleFonts.roboto(color: Colors.grey[700]),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.red[200]!, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
                borderRadius: BorderRadius.circular(10),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            items:
                categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category.name,
                    child: Text(
                      category.name,
                      style: GoogleFonts.roboto(color: Colors.black87),
                    ),
                  );
                }).toList(),
            onChanged:
                (value) => setState(() {
                  _selectedCategory = value;
                  // Reset sizes if toggling hat category
                  if (value?.toLowerCase() == 'hat' ||
                      value?.toLowerCase() == 'hats') {
                    if (!_isHat) {
                      _sizes.clear();
                      _isHat = true;
                    }
                  } else if (_isHat) {
                    _sizes.clear();
                    _isHat = false;
                  }
                }),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select a category';
              }
              return null;
            },
          ),
        );
      },
      loading: () => const CircularProgressIndicator(color: Colors.red),
      error: (error, _) => Text('Error: $error'),
    );
  }

  Widget _buildImageUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Image',
          style: GoogleFonts.roboto(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child:
              _imageUrl != null
                  ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                      imageUrl: _imageUrl!,
                      fit: BoxFit.cover,
                      placeholder:
                          (context, url) => const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      errorWidget:
                          (context, url, error) =>
                              const Icon(Icons.image_not_supported, size: 48),
                    ),
                  )
                  : _imageBytes != null
                  ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(_imageBytes!, fit: BoxFit.cover),
                  )
                  : _imageFile != null
                  ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(_imageFile!, fit: BoxFit.cover),
                  )
                  : Center(
                    child: IconButton(
                      icon: Icon(
                        Icons.add_photo_alternate,
                        size: 48,
                        color: Colors.red[200],
                      ),
                      onPressed: _pickImage,
                    ),
                  ),
        ),
        const SizedBox(height: 8),
        Center(
          child: ElevatedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.photo_camera, color: Colors.white),
            label: Text(
              'Upload Image',
              style: GoogleFonts.roboto(color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[200],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildColorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Colors',
          style: GoogleFonts.roboto(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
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
              Wrap(
                spacing: 8,
                children:
                    _colors.map((color) {
                      return Chip(
                        backgroundColor: color,
                        deleteIconColor: Colors.white,
                        label: const Text(''),
                        onDeleted: () => _removeColor(color),
                      );
                    }).toList(),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _showColorPicker(context),
                icon: const Icon(Icons.color_lens, color: Colors.white),
                label: Text(
                  'Add Color',
                  style: GoogleFonts.roboto(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[200],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSizeSection() {
    final availableSizes = _isHat ? _hatSizes : _defaultSizes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Sizes',
          style: GoogleFonts.roboto(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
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
              Wrap(
                spacing: 8,
                children:
                    _sizes.map((size) {
                      return Chip(
                        backgroundColor: Colors.red[200],
                        label: Text(
                          size,
                          style: GoogleFonts.roboto(color: Colors.white),
                        ),
                        onDeleted: () => _removeSize(size),
                        deleteIconColor: Colors.white,
                      );
                    }).toList(),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children:
                    availableSizes.map((size) {
                      final isSelected = _sizes.contains(size);
                      return FilterChip(
                        label: Text(size),
                        selected: isSelected,
                        selectedColor: Colors.red[200],
                        checkmarkColor: Colors.white,
                        labelStyle: GoogleFonts.roboto(
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            _addSize(size);
                          } else {
                            _removeSize(size);
                          }
                        },
                      );
                    }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showColorPicker(BuildContext context) {
    Color pickedColor = Colors.red;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Pick a color',
            style: GoogleFonts.roboto(
              color: Colors.red[200],
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: pickedColor,
              onColorChanged: (color) => pickedColor = color,
              enableAlpha: false,
              pickerAreaHeightPercent: 0.8,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.roboto(color: Colors.grey[700]),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                _addColor(pickedColor);
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[200]),
              child: Text(
                'Select',
                style: GoogleFonts.roboto(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
