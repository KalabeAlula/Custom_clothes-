import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/Web/features/profile/change_password_widget.dart';
import 'package:custom_ware_clothes/widgets/landing/landing_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    // Load cart data when component mounts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cartProvider.notifier).fetchCart();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProfileAsync = ref.watch(currentUserProvider);

    // Remove the cart fetch call from here
    final cartItems = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      endDrawer:
          const Drawer(), // Cart drawer will be provided by CartDrawerWrapper
      body: Column(
        children: [
          const LandingNavBar(),
          Expanded(
            child: userProfileAsync.when(
              data: (userProfile) {
                if (userProfile == null) {
                  return const Center(
                    child: Text(
                      'Please login to view your profile',
                      style: TextStyle(color: Colors.black),
                    ),
                  );
                }

                // Initialize controllers if not editing
                if (!_isEditing) {
                  _nameController.text = userProfile.fullName ?? '';
                  _emailController.text = userProfile.email ?? '';
                  _phoneController.text = userProfile.phone ?? '';
                  _addressController.text = userProfile.address ?? '';
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'My Profile',
                            style: GoogleFonts.oswald(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Manage your account information and orders',
                            style: TextStyle(
                              color: Colors.grey[800],
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 32),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Left side - User info and security
                              Expanded(
                                flex: 3,
                                child: Column(
                                  children: [
                                    // Personal Information Card
                                    Card(
                                      color: Colors.grey[200],
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(24.0),
                                        child: Form(
                                          key: _formKey,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    'Personal Information',
                                                    style: GoogleFonts.oswald(
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                  IconButton(
                                                    icon: Icon(
                                                      _isEditing
                                                          ? Icons.save
                                                          : Icons.edit,
                                                      color: Colors.red[200],
                                                    ),
                                                    onPressed: () {
                                                      if (_isEditing) {
                                                        if (_formKey
                                                            .currentState!
                                                            .validate()) {
                                                          _saveProfile(
                                                            userProfile.id,
                                                          );
                                                        }
                                                      } else {
                                                        setState(() {
                                                          _isEditing = true;
                                                        });
                                                      }
                                                    },
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 24),
                                              // Name field
                                              _buildTextField(
                                                label: 'Full Name',
                                                controller: _nameController,
                                                enabled: _isEditing,
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.isEmpty) {
                                                    return 'Please enter your name';
                                                  }
                                                  return null;
                                                },
                                              ),
                                              const SizedBox(height: 16),
                                              // Email field
                                              _buildTextField(
                                                label: 'Email',
                                                controller: _emailController,
                                                enabled:
                                                    false, // Email can't be changed
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.isEmpty) {
                                                    return 'Please enter your email';
                                                  }
                                                  return null;
                                                },
                                              ),
                                              const SizedBox(height: 16),
                                              // Phone field
                                              _buildTextField(
                                                label: 'Phone',
                                                controller: _phoneController,
                                                enabled: _isEditing,
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.isEmpty) {
                                                    return 'Please enter your phone number';
                                                  }
                                                  return null;
                                                },
                                              ),
                                              const SizedBox(height: 16),
                                              // Address field
                                              _buildTextField(
                                                label: 'Address',
                                                controller: _addressController,
                                                enabled: _isEditing,
                                                maxLines: 3,
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.isEmpty) {
                                                    return 'Please enter your address';
                                                  }
                                                  return null;
                                                },
                                              ),
                                              const SizedBox(height: 24),
                                              if (_isEditing)
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                  children: [
                                                    TextButton(
                                                      onPressed: () {
                                                        setState(() {
                                                          _isEditing = false;
                                                          // Reset form
                                                          _nameController.text =
                                                              userProfile
                                                                  .fullName ??
                                                              '';
                                                          _phoneController
                                                                  .text =
                                                              userProfile
                                                                  .phone ??
                                                              '';
                                                          _addressController
                                                                  .text =
                                                              userProfile
                                                                  .address ??
                                                              '';
                                                        });
                                                      },
                                                      child: const Text(
                                                        'Cancel',
                                                        style: TextStyle(
                                                          color: Colors.black,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 16),
                                                    ElevatedButton(
                                                      onPressed: () {
                                                        if (_formKey
                                                            .currentState!
                                                            .validate()) {
                                                          _saveProfile(
                                                            userProfile.id,
                                                          );
                                                        }
                                                      },
                                                      style:
                                                          ElevatedButton.styleFrom(
                                                            backgroundColor:
                                                                Colors.red[200],
                                                          ),
                                                      child: const Text(
                                                        'Save Changes',
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Add space between the personal info and password change
                                    const SizedBox(height: 24),

                                    // Password Change Widget
                                    const ChangePasswordWidget(),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 24),
                              // Right side - Recent orders and cart
                              Expanded(
                                flex: 2,
                                child: Column(
                                  children: [
                                    Card(
                                      color: Colors.grey[200],
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(24.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Cart Summary',
                                              style: GoogleFonts.oswald(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black,
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            if (cartItems.isEmpty)
                                              const Padding(
                                                padding: EdgeInsets.symmetric(
                                                  vertical: 24.0,
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    'Your cart is empty',
                                                    style: TextStyle(
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                ),
                                              )
                                            else
                                              ListView.builder(
                                                shrinkWrap: true,
                                                physics:
                                                    const NeverScrollableScrollPhysics(),
                                                itemCount:
                                                    cartItems.length > 3
                                                        ? 3
                                                        : cartItems.length,
                                                itemBuilder: (context, index) {
                                                  final item = cartItems[index];
                                                  return ListTile(
                                                    contentPadding:
                                                        EdgeInsets.zero,
                                                    title: Text(
                                                      item.product.name,
                                                      style: const TextStyle(
                                                        color: Colors.black,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    subtitle: Text(
                                                      'Size: ${item.size} | Qty: ${item.quantity}',
                                                      style: TextStyle(
                                                        color: Colors.grey[800],
                                                      ),
                                                    ),
                                                    trailing: Text(
                                                      '\$${(item.price * item.quantity).toStringAsFixed(2)}',
                                                      style: const TextStyle(
                                                        color: Colors.black,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            const SizedBox(height: 16),
                                            const Divider(color: Colors.black),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                const Text(
                                                  'Total Items:',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                  ),
                                                ),
                                                Text(
                                                  '${cartItems.fold(0, (sum, item) => sum + item.quantity)}',
                                                  style: const TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                const Text(
                                                  'Total Price:',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                  ),
                                                ),
                                                Text(
                                                  '\$${ref.read(cartProvider.notifier).totalPrice.toStringAsFixed(2)}',
                                                  style: const TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 16),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton(
                                                onPressed:
                                                    cartItems.isNotEmpty
                                                        ? () =>
                                                            Navigator.pushNamed(
                                                              context,
                                                              '/checkout',
                                                            )
                                                        : null,
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      Colors.red[200],
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 12,
                                                      ),
                                                ),
                                                child: const Text(
                                                  'Go to Checkout',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        ref.read(logoutProvider)();
                                        Navigator.of(
                                          context,
                                        ).pushReplacementNamed('/');
                                      },
                                      icon: const Icon(Icons.logout),
                                      label: const Text('Logout'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red[200],
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(
                                          double.infinity,
                                          48,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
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
                      'Error loading profile: $error',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool enabled = true,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.black, fontSize: 14)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          validator: validator,
          style: const TextStyle(color: Colors.black),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            enabled: enabled,
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _saveProfile(String userId) async {
    final userViewModel = ref.read(userViewModelProvider);
    final currentUserAsync = ref.read(currentUserProvider);

    currentUserAsync.whenData((user) async {
      if (user != null) {
        final updatedUser = user.copyWith(
          fullName: _nameController.text,
          phone: _phoneController.text,
          address: _addressController.text,
        );

        try {
          await userViewModel.updateUser(updatedUser);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile updated successfully')),
            );
            setState(() {
              _isEditing = false;
            });
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error updating profile: $e')),
            );
          }
        }
      }
    });
  }
}
