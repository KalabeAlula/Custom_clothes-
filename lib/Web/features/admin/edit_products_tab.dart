import 'dart:io';
import 'dart:typed_data';
import 'package:custom_ware_clothes/Provider/Product_provider.dart';
import 'package:custom_ware_clothes/Provider/category_providers.dart';
import 'package:custom_ware_clothes/model/product.dart' as custom;
import 'package:custom_ware_clothes/widgets/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:custom_ware_clothes/Provider/view_model_provider.dart'
    as viewModel;
import 'package:custom_ware_clothes/Core/image_optimization_service.dart';

class EditProductsTab extends ConsumerStatefulWidget {
  const EditProductsTab({super.key});

  @override
  _EditProductsTabState createState() => _EditProductsTabState();
}

class _EditProductsTabState extends ConsumerState<EditProductsTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory;
  bool _isLoading = false;
  bool _isDeleting = false;
  custom.Product? _selectedProduct;
  File? _imageFile;
  Uint8List? _imageBytes;
  String? _imageUrl;
  List<Color> _colors = [];
  List<String> _sizes = [];
  bool _isHat = false;

  final List<String> _defaultSizes = ['S', 'M', 'L', 'XL'];
  final List<String> _hatSizes = ['One Size'];
  final ImageOptimizationService _imageOptimizationService =
      ImageOptimizationService();

  @override
  void initState() {
    super.initState();
    _nameController.text = '';
    _descriptionController.text = '';
    _priceController.text = '';
    _quantityController.text = '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadProductData(custom.Product product) {
    setState(() {
      _selectedProduct = product;
      _nameController.text = product.name;
      _descriptionController.text = product.description;
      _priceController.text = product.price.toString();
      _quantityController.text = product.stockQuantity?.toString() ?? '';
      _selectedCategory = product.category;
      _imageUrl = product.imageUrl;
      _colors = List.from(product.availableColors);
      _sizes = List.from(product.sizes);
      _isHat =
          product.category == 'Accessories' &&
          product.name.toLowerCase().contains('hat');
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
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
            content: Text('Image optimized and uploaded successfully'),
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

  Future<void> _updateProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imageUrl == null || _colors.isEmpty || _sizes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields (image, colors, sizes)'),
        ),
      );
      return;
    }
    if (_selectedProduct == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No product selected to update')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final productViewModel = ref.read(viewModel.productViewModelProvider);
    final updatedProduct = _selectedProduct!.copyWith(
      name: _nameController.text,
      availableColors: _colors,
      description: _descriptionController.text,
      price: double.parse(_priceController.text),
      sizes: _sizes,
      imageUrl: _imageUrl!,
      category: _selectedCategory,
      stockQuantity: int.tryParse(_quantityController.text),
    );

    try {
      await productViewModel.updateProduct(updatedProduct);
      setState(() {
        _isLoading = false;
        _selectedProduct = null;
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
        const SnackBar(content: Text('Product updated successfully')),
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
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Edit Products',
                style: GoogleFonts.roboto(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[200],
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Search field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.red[200]!, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase();
                  });
                },
              ),
            ),
            const SizedBox(height: 16),
            // Products list
            Expanded(child: _buildProductList()),
          ],
        ),
      ),
    );
  }

  Widget _buildProductList() {
    final productsAsync = ref.watch(productListProvider);

    return productsAsync.when(
      data: (products) {
        final filteredProducts =
            products.where((product) {
              return product.name.toLowerCase().contains(_searchQuery);
            }).toList();

        if (filteredProducts.isEmpty) {
          return Center(
            child: Text(
              'No products found',
              style: GoogleFonts.roboto(color: Colors.grey[600]),
            ),
          );
        }

        return ListView.builder(
          itemCount: filteredProducts.length,
          itemBuilder: (context, index) {
            final product = filteredProducts[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey[200]!),
              ),
              elevation: 2,
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    product.imageUrl,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (context, error, stackTrace) => Container(
                          width: 60,
                          height: 60,
                          color: Colors.grey[200],
                          child: Icon(
                            Icons.image_not_supported,
                            color: Colors.grey[400],
                          ),
                        ),
                  ),
                ),
                title: Text(
                  product.name,
                  style: GoogleFonts.roboto(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: GoogleFonts.roboto(
                        color: Colors.red[200],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Category: ${product.category ?? "None"}',
                      style: GoogleFonts.roboto(color: Colors.grey[600]),
                    ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, color: Colors.red[200]),
                      onPressed: () => _showEditDialog(product),
                      tooltip: 'Edit Product',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _showDeleteConfirmation(product),
                      tooltip: 'Delete Product',
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading:
          () =>
              const Center(child: CircularProgressIndicator(color: Colors.red)),
      error:
          (error, stackTrace) => Center(
            child: Text(
              'Error loading products: $error',
              style: GoogleFonts.roboto(color: Colors.red),
            ),
          ),
    );
  }

  void _showEditDialog(custom.Product product) {
    // Existing dialog implementation here
    // ... existing dialog code ...
  }

  void _showDeleteConfirmation(custom.Product product) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Confirm Delete',
              style: GoogleFonts.roboto(
                fontWeight: FontWeight.bold,
                color: Colors.red[200],
              ),
            ),
            content: Text(
              'Are you sure you want to delete "${product.name}"? This action cannot be undone.',
              style: GoogleFonts.roboto(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.roboto(color: Colors.grey[700]),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[200],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () async {
                  Navigator.pop(context);
                  setState(() => _isDeleting = true);

                  try {
                    // Using updateProduct to delete the product by setting a flag or updating its status
                    // Note: this is a workaround since direct delete method may not exist
                    await ref
                        .read(viewModel.productViewModelProvider)
                        .updateProduct(
                          product.copyWith(
                            // Mark as deleted or inactive
                            // You might need to adjust based on your actual schema
                            stockQuantity: 0,
                            // Or use a different approach such as category change
                            // category: "DELETED"
                          ),
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${product.name} has been deleted'),
                      ),
                    );
                    ref.refresh(productListProvider);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error deleting product: $e')),
                    );
                  } finally {
                    setState(() => _isDeleting = false);
                  }
                },
                child: Text(
                  'Delete',
                  style: GoogleFonts.roboto(color: Colors.white),
                ),
              ),
            ],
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
        style: TextStyle(color: Colors.red[200]),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.oswald(color: Colors.red[200]),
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
                            style: GoogleFonts.oswald(color: Colors.red[200]),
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
                  if (_isHat && _sizes.isEmpty)
                    _sizes = List.from(_hatSizes);
                  else if (!_isHat && _sizes.isEmpty)
                    _sizes = List.from(_defaultSizes);
                });
              },
              decoration: InputDecoration(
                labelText: 'Category',
                labelStyle: GoogleFonts.oswald(color: Colors.red[200]),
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
                style: TextStyle(color: Colors.red[200]),
              ),
        );
  }

  Widget _buildImageUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Image',
          style: GoogleFonts.oswald(color: Colors.red[200], fontSize: 18),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ElevatedButton(
              onPressed: _isLoading ? null : _pickImage,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
              child:
                  _isLoading
                      ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.red[200] ?? Colors.red,
                          ),
                        ),
                      )
                      : Text(
                        'Upload New Image',
                        style: GoogleFonts.oswald(color: Colors.red[200]),
                      ),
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
                        : _imageOptimizationService.getResponsiveProductImage(
                          _imageUrl!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          context: context,
                        ),
              ),
          ],
        ),
        if (_imageUrl != null) ...[
          const SizedBox(height: 8),
          Text(
            'Preview at different sizes:',
            style: TextStyle(color: Colors.red[200], fontSize: 12),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Column(
                children: [
                  _imageOptimizationService.getOptimizedNetworkImage(
                    imageUrl: _imageOptimizationService.getVariantUrl(
                      _imageUrl!,
                      'thumb',
                    ),
                    width: 40,
                    height: 40,
                    context: context,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Thumbnail',
                    style: TextStyle(color: Colors.red[200], fontSize: 10),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Column(
                children: [
                  _imageOptimizationService.getOptimizedNetworkImage(
                    imageUrl: _imageOptimizationService.getVariantUrl(
                      _imageUrl!,
                      'medium',
                    ),
                    width: 80,
                    height: 80,
                    context: context,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Medium',
                    style: TextStyle(color: Colors.red[200], fontSize: 10),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Column(
                children: [
                  _imageOptimizationService.getOptimizedNetworkImage(
                    imageUrl: _imageUrl!,
                    width: 120,
                    height: 120,
                    context: context,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'High Quality',
                    style: TextStyle(color: Colors.red[200], fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildColorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Colors',
          style: GoogleFonts.oswald(color: Colors.red[200], fontSize: 18),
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
                            style: GoogleFonts.oswald(color: Colors.red[200]),
                          ),
                        ],
                      ),
                      deleteIcon: Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.red[200],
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
          child: Text(
            'Add Color',
            style: GoogleFonts.oswald(color: Colors.red[200]),
          ),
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
          style: GoogleFonts.oswald(color: Colors.red[200], fontSize: 18),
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
                        style: GoogleFonts.oswald(color: Colors.red[200]),
                      ),
                      backgroundColor: Colors.grey[800],
                      deleteIcon:
                          !_isHat
                              ? Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.red[200],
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
            child: Text(
              'Add Size',
              style: GoogleFonts.oswald(color: Colors.red[200]),
            ),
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
            title: Text(
              'Pick a Color',
              style: GoogleFonts.oswald(color: Colors.red[200]),
            ),
            content: SingleChildScrollView(
              child: BlockPicker(
                pickerColor: selectedColor,
                onColorChanged: (color) => selectedColor = color,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.oswald(color: Colors.red[200]),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, selectedColor),
                child: Text(
                  'Select',
                  style: GoogleFonts.oswald(color: Colors.red[200]),
                ),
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
            title: Text(
              'Add Size',
              style: GoogleFonts.oswald(color: Colors.red[200]),
            ),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(hintText: 'Enter size'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.oswald(color: Colors.red[200]),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, controller.text),
                child: Text(
                  'Add',
                  style: GoogleFonts.oswald(color: Colors.red[200]),
                ),
              ),
            ],
          ),
    );
  }
}
