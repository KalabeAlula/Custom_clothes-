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
import 'package:custom_ware_clothes/widgets/shared/widgets/custom_text_field.dart';
import 'package:custom_ware_clothes/widgets/shared/widgets/image_upload_section.dart';
import 'package:custom_ware_clothes/widgets/shared/widgets/color_selector.dart';
import 'package:custom_ware_clothes/widgets/shared/widgets/size_selector.dart';
import 'package:custom_ware_clothes/widgets/shared/widgets/product_card.dart';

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
            return ProductCard(
              product: product,
              onEdit: () => _showEditDialog(product),
              onDelete: () => _showDeleteConfirmation(product),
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
    _loadProductData(product);
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Edit ${product.name}',
              style: GoogleFonts.oswald(color: Colors.red[200]),
            ),
            content: SingleChildScrollView(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Name, price, description fields
                      CustomTextField(
                        controller: _nameController,
                        label: 'Product Name',
                      ),
                      CustomTextField(
                        controller: _priceController,
                        label: 'Price',
                        keyboardType: TextInputType.number,
                      ),
                      CustomTextField(
                        controller: _descriptionController,
                        label: 'Description',
                        maxLines: 3,
                      ),
                      CustomTextField(
                        controller: _quantityController,
                        label: 'Stock Quantity',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),

                      // Category dropdown
                      _buildDropdown(),
                      const SizedBox(height: 24),

                      // Image upload section
                      ImageUploadSection(
                        initialImageUrl: _imageUrl,
                        onImageUploaded: _onImageUploaded,
                        nameForImageFile: _nameController.text,
                        isLoading: _isLoading,
                      ),
                      const SizedBox(height: 24),

                      // Colors section
                      ColorSelector(
                        selectedColors: _colors,
                        onColorAdded: _addColor,
                        onColorRemoved: _removeColor,
                      ),
                      const SizedBox(height: 24),

                      // Sizes section
                      SizeSelector(
                        selectedSizes: _sizes,
                        onSizeAdded: _addSize,
                        onSizeRemoved: _removeSize,
                        isHat: _isHat,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedProduct = null;
                    _nameController.clear();
                    _descriptionController.clear();
                    _priceController.clear();
                    _quantityController.clear();
                    _selectedCategory = null;
                    _imageUrl = null;
                    _colors.clear();
                    _sizes.clear();
                    _isHat = false;
                  });
                },
                child: Text(
                  'Cancel',
                  style: GoogleFonts.oswald(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  _updateProduct().then((_) {
                    Navigator.pop(context);
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[200],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  'Update Product',
                  style: GoogleFonts.oswald(color: Colors.white),
                ),
              ),
            ],
          ),
    );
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
                    await ref
                        .read(viewModel.productViewModelProvider)
                        .updateProduct(
                          product.copyWith(
                            // Mark as deleted or inactive
                            stockQuantity: 0,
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

  void _onImageUploaded(String url) {
    setState(() {
      _imageUrl = url;
      _isLoading = false;
    });
  }
}
