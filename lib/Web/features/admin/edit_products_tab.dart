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

class EditProductsTab extends ConsumerStatefulWidget {
  const EditProductsTab({super.key});

  @override
  _EditProductsTabState createState() => _EditProductsTabState();
}

class _EditProductsTabState extends ConsumerState<EditProductsTab> {
  custom.Product? _selectedProduct;
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _quantityController;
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
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
    _priceController = TextEditingController();
    _quantityController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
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
      child: Card(
        color: Colors.grey[850],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product List
              Expanded(
                flex: 1,
                child: ref
                    .watch(productListProvider)
                    .when(
                      data:
                          (products) => ListView.builder(
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              final product = products[index];
                              return ListTile(
                                title: Text(
                                  product.name,
                                  style: GoogleFonts.oswald(
                                    color: Colors.red[200],
                                  ),
                                ),
                                subtitle: Text(
                                  'Price: ${product.formattedPrice}',
                                  style: GoogleFonts.oswald(
                                    color: Colors.red[200],
                                  ),
                                ),
                                onTap: () => _loadProductData(product),
                                selected: _selectedProduct?.id == product.id,
                                selectedTileColor: Colors.grey[700],
                              );
                            },
                          ),
                      loading:
                          () =>
                              const Center(child: CircularProgressIndicator()),
                      error:
                          (error, stack) => Center(
                            child: Text(
                              'Error: $error',
                              style: TextStyle(color: Colors.red[200]),
                            ),
                          ),
                    ),
              ),
              const SizedBox(width: 16),
              // Edit Form
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Edit Product',
                          style: GoogleFonts.oswald(
                            fontSize: 20,
                            color: Colors.red[200],
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_selectedProduct == null)
                          Text(
                            'Select a product to edit',
                            style: TextStyle(color: Colors.red[200]),
                          )
                        else ...[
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
                                onPressed: _updateProduct,
                                child: Text(
                                  'Update Product',
                                  style: GoogleFonts.oswald(fontSize: 18),
                                ),
                              ),
                        ],
                      ],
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
              onPressed: _pickImage,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
              child: Text(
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
