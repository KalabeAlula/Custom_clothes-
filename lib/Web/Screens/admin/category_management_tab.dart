import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/model/Category.dart' as custom;
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/Provider/category_providers.dart';

// Provider for category list with refresh capability
final categoryManagementProvider =
    AsyncNotifierProvider<CategoryManagementNotifier, List<custom.Category>>(
      CategoryManagementNotifier.new,
    );

class CategoryManagementNotifier extends AsyncNotifier<List<custom.Category>> {
  @override
  Future<List<custom.Category>> build() async {
    final categoryViewModel = ref.read(categoryViewModelProvider);
    return await categoryViewModel.getAllCategories();
  }

  Future<void> addCategory(String name) async {
    final categoryViewModel = ref.read(categoryViewModelProvider);
    final newCategory = custom.Category(id: 0, name: name);
    await categoryViewModel.createCategory(newCategory);
    _invalidateAllCategoryProviders();
  }

  Future<void> updateCategory(custom.Category category) async {
    final categoryViewModel = ref.read(categoryViewModelProvider);
    await categoryViewModel.updateCategory(category);
    _invalidateAllCategoryProviders();
  }

  Future<void> deleteCategory(int categoryId) async {
    final categoryViewModel = ref.read(categoryViewModelProvider);
    await categoryViewModel.deleteCategory(categoryId);
    _invalidateAllCategoryProviders();
  }

  void _invalidateAllCategoryProviders() {
    ref.invalidateSelf();
    ref.invalidate(categoryListProvider);
  }
}

class CategoryManagementTab extends ConsumerStatefulWidget {
  const CategoryManagementTab({super.key});

  @override
  ConsumerState<CategoryManagementTab> createState() =>
      _CategoryManagementTabState();
}

class _CategoryManagementTabState extends ConsumerState<CategoryManagementTab> {
  final _categoryNameController = TextEditingController();
  custom.Category? _editingCategory;

  @override
  void dispose() {
    _categoryNameController.dispose();
    super.dispose();
  }

  void _saveCategory() async {
    final name = _categoryNameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a category name')),
      );
      return;
    }

    try {
      if (_editingCategory == null) {
        await ref.read(categoryManagementProvider.notifier).addCategory(name);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Category added successfully')),
          );
        }
      } else {
        final updated = _editingCategory!.copyWith(name: name);
        await ref
            .read(categoryManagementProvider.notifier)
            .updateCategory(updated);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Category updated successfully')),
          );
        }
      }
      _resetForm();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  void _editCategory(custom.Category category) {
    setState(() {
      _editingCategory = category;
      _categoryNameController.text = category.name;
    });
  }

  void _resetForm() {
    setState(() {
      _editingCategory = null;
      _categoryNameController.clear();
    });
  }

  void _confirmDelete(custom.Category category) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.white,
            title: Text(
              'Delete Category',
              style: GoogleFonts.roboto(
                color: Colors.red[200],
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              'Are you sure you want to delete "${category.name}"?\n\nThis may affect products assigned to this category.',
              style: GoogleFonts.roboto(color: Colors.grey[700]),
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
                onPressed: () async {
                  Navigator.of(context).pop();
                  try {
                    await ref
                        .read(categoryManagementProvider.notifier)
                        .deleteCategory(category.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Category deleted successfully'),
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error deleting category: $e')),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: Text(
                  'Delete',
                  style: GoogleFonts.roboto(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoryManagementProvider);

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
                'Category Management',
                style: GoogleFonts.roboto(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[200],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add, edit, or remove product categories',
                style: GoogleFonts.roboto(color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),

              // Category form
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
                      _editingCategory == null
                          ? 'Add New Category'
                          : 'Edit Category',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _categoryNameController,
                            decoration: InputDecoration(
                              labelText: 'Category Name',
                              labelStyle: GoogleFonts.roboto(
                                color: Colors.grey[700],
                              ),
                              hintText: 'e.g., T-Shirts, Hoodies, Accessories',
                              hintStyle: GoogleFonts.roboto(
                                color: Colors.grey[400],
                              ),
                              prefixIcon: Icon(
                                Icons.category,
                                color: Colors.red[200],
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
                            onSubmitted: (_) => _saveCategory(),
                          ),
                        ),
                        const SizedBox(width: 16),
                        if (_editingCategory != null)
                          TextButton(
                            onPressed: _resetForm,
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.roboto(
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: _saveCategory,
                          icon: Icon(
                            _editingCategory == null ? Icons.add : Icons.save,
                            color: Colors.white,
                            size: 18,
                          ),
                          label: Text(
                            _editingCategory == null ? 'Add' : 'Update',
                            style: GoogleFonts.roboto(color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[200],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Category list
              Expanded(
                child: categoriesAsync.when(
                  data: (categories) {
                    if (categories.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.category_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No categories yet',
                              style: GoogleFonts.roboto(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Add your first category above',
                              style: GoogleFonts.roboto(
                                color: Colors.grey[400],
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        return _CategoryCard(
                          category: category,
                          onEdit: () => _editCategory(category),
                          onDelete: () => _confirmDelete(category),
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
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 48,
                              color: Colors.red[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Error loading categories',
                              style: GoogleFonts.roboto(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$error',
                              style: GoogleFonts.roboto(
                                color: Colors.grey[600],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed:
                                  () => ref.invalidate(
                                    categoryManagementProvider,
                                  ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red[200],
                              ),
                              child: Text(
                                'Retry',
                                style: GoogleFonts.roboto(color: Colors.white),
                              ),
                            ),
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
}

class _CategoryCard extends StatelessWidget {
  final custom.Category category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryCard({
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.red[50],
          child: Icon(Icons.category, color: Colors.red[200], size: 20),
        ),
        title: Text(
          category.name,
          style: GoogleFonts.roboto(
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        subtitle: Text(
          'ID: ${category.id}',
          style: GoogleFonts.roboto(fontSize: 12, color: Colors.grey[500]),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit, color: Colors.blue[400]),
              onPressed: onEdit,
              tooltip: 'Edit category',
            ),
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red[400]),
              onPressed: onDelete,
              tooltip: 'Delete category',
            ),
          ],
        ),
      ),
    );
  }
}
