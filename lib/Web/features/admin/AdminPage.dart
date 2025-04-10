import 'dart:io';
import 'dart:typed_data';
import 'package:custom_ware_clothes/Provider/Product_type_provider.dart';
import 'package:custom_ware_clothes/Provider/auth_provider.dart';
import 'package:custom_ware_clothes/Provider/category_providers.dart';
import 'package:custom_ware_clothes/Provider/order_providers.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/model/order.dart' as custom;
import 'package:custom_ware_clothes/model/product.dart' as custom;
import 'package:custom_ware_clothes/model/productVarinat.dart' as custom;

import 'package:custom_ware_clothes/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AdminPage extends ConsumerWidget {
  const AdminPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(authUserProvider);

    return userAsync.when(
      data: (user) {
        if (user == null || user.role != 'admin') {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Text(
                'Access Denied: Admin Only',
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }
        return _AdminPageContent();
      },
      loading:
          () => const Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: CircularProgressIndicator(color: Colors.white)),
          ),
      error:
          (error, stack) => Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Text(
                'Error loading user: $error',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
    );
  }
}

class _AdminPageContent extends ConsumerStatefulWidget {
  @override
  _AdminPageState createState() => _AdminPageState();
}

class _AdminPageState extends ConsumerState<_AdminPageContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text('Admin Panel', style: GoogleFonts.oswald(fontSize: 24)),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelStyle: GoogleFonts.oswald(fontSize: 16),
          unselectedLabelStyle: GoogleFonts.oswald(fontSize: 16),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Products'),
            Tab(text: 'Stock Management'),
            Tab(text: 'Transactions'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProductTab(),
          _buildStockManagementTab(),
          _buildTransactionsTab(),
        ],
      ),
    );
  }

  Widget _buildProductTab() {
    return _ProductTab();
  }

  Widget _buildStockManagementTab() {
    return ref
        .watch(productListProvider)
        .when(
          data: (products) {
            final productMap = {
              for (var product in products) product.id: product.name,
            };
            return ref
                .watch(productVariantsProvider(0))
                .when(
                  // Using 0 as a placeholder; adjust if needed
                  data: (variants) {
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Card(
                        color: Colors.grey[850],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Manage Stock',
                                style: GoogleFonts.oswald(
                                  fontSize: 20,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildStockTable(variants, productMap),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  loading:
                      () => const Center(child: CircularProgressIndicator()),
                  error:
                      (error, stack) => Center(
                        child: Text(
                          'Error: $error',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error:
              (error, stack) => Center(
                child: Text(
                  'Error: $error',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
        );
  }

  Widget _buildStockTable(
    List<custom.ProductVariant> variants,
    Map<int, String> productMap,
  ) {
    return Expanded(
      child: SingleChildScrollView(
        child: DataTable(
          columnSpacing: 20,
          headingRowColor: MaterialStateColor.resolveWith(
            (states) => Colors.grey[800]!,
          ),
          dataRowColor: MaterialStateColor.resolveWith(
            (states) => Colors.grey[900]!,
          ),
          columns: [
            DataColumn(
              label: Text(
                'PRODUCT',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'COLOR',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'SIZE',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'QUANTITY',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'ACTIONS',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
          ],
          rows:
              variants.map((variant) {
                final productName = productMap[variant.productId] ?? 'Unknown';
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        productName,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    DataCell(
                      Container(width: 20, height: 20, color: variant.color),
                    ),
                    DataCell(
                      Text(
                        variant.size,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    DataCell(
                      Text(
                        variant.stockQuantity.toString(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    DataCell(
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white),
                        onPressed: () => _showEditStockDialog(context, variant),
                      ),
                    ),
                  ],
                );
              }).toList(),
        ),
      ),
    );
  }

  Future<void> _showEditStockDialog(
    BuildContext context,
    custom.ProductVariant variant,
  ) async {
    final controller = TextEditingController(
      text: variant.stockQuantity.toString(),
    );
    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Edit Stock for ${variant.size} (${variant.color.toHex()})',
              style: GoogleFonts.oswald(),
            ),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'New Quantity'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: GoogleFonts.oswald()),
              ),
              TextButton(
                onPressed: () async {
                  final newQuantity = int.tryParse(controller.text);
                  if (newQuantity != null && newQuantity >= 0) {
                    final updatedVariant = variant.copyWith(
                      stockQuantity: newQuantity,
                    );
                    await ref
                        .read(productVariantViewModelProvider)
                        .updateProductVariant(updatedVariant);
                    Navigator.pop(context);
                    setState(() {}); // Refresh UI
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a valid quantity'),
                      ),
                    );
                  }
                },
                child: Text('Save', style: GoogleFonts.oswald()),
              ),
            ],
          ),
    );
  }

  Widget _buildTransactionsTab() {
    return ref
        .watch(userOrdersProvider)
        .when(
          data: (orders) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                color: Colors.grey[850],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Transaction History',
                        style: GoogleFonts.oswald(
                          fontSize: 20,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildTransactionTable(orders),
                    ],
                  ),
                ),
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error:
              (error, stack) => Center(
                child: Text(
                  'Error: $error',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
        );
  }

  Widget _buildTransactionTable(List<custom.Order> orders) {
    return Expanded(
      child: SingleChildScrollView(
        child: DataTable(
          columnSpacing: 20,
          headingRowColor: MaterialStateColor.resolveWith(
            (states) => Colors.grey[800]!,
          ),
          dataRowColor: MaterialStateColor.resolveWith(
            (states) => Colors.grey[900]!,
          ),
          columns: [
            DataColumn(
              label: Text(
                'DATE',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'CUSTOMER',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'ITEMS',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'TOTAL',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'STATUS',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
          ],
          rows:
              orders.map((order) {
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        order.orderDate.toString(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    DataCell(
                      Text(
                        order.fullName,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    DataCell(
                      Text(
                        order.items.length.toString(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    DataCell(
                      Text(
                        '\$${order.totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    DataCell(
                      Text(
                        order.status,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                );
              }).toList(),
        ),
      ),
    );
  }
}

class _ProductTab extends ConsumerStatefulWidget {
  @override
  _ProductTabState createState() => _ProductTabState();
}

class _ProductTabState extends ConsumerState<_ProductTab> {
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
              .from('product_images')
              .uploadBinary(
                fileName,
                bytes,
                fileOptions: const FileOptions(contentType: 'image/jpeg'),
              );
          final publicUrl = supabase.storage
              .from('product_images')
              .getPublicUrl(fileName);
          setState(() => _imageUrl = publicUrl);
        } else {
          setState(() => _imageFile = File(pickedFile.path));
          await supabase.storage
              .from('product_images')
              .upload(fileName, _imageFile!);
          final publicUrl = supabase.storage
              .from('product_images')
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
    final product = custom.Product(
      id: -1,
      name: _nameController.text,
      availableColors: _colors,
      description: _descriptionController.text,
      price: double.parse(_priceController.text),
      sizes: _sizes,
      imageUrl: _imageUrl!,
      createdAt: DateTime.now(),
      stockQuantity: int.parse(_quantityController.text),
      category: _selectedCategory,
    );

    try {
      final createdProduct = await productViewModel.createProduct(product);
      if (createdProduct == null) throw Exception('Failed to create product');

      final stockPerVariant =
          (product.stockQuantity ?? 0) ~/ (_colors.length * _sizes.length);
      for (var color in _colors) {
        for (var size in _sizes) {
          final variant = custom.ProductVariant(
            id: 0,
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
                          errorBuilder: (_, __, ___) {
                            return const Icon(
                              Icons.error,
                              color: Colors.red,
                              size: 60,
                            );
                          },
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
