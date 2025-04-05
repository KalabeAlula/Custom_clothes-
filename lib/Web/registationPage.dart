import 'package:custom_ware_clothes/presentation/shared/widgets/CustomWidget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/provider.dart'; // Ensure this import is correct

class RegistrationPage extends ConsumerStatefulWidget {
  const RegistrationPage({super.key});

  @override
  ConsumerState<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends ConsumerState<RegistrationPage> {
  @override
  void initState() {
    super.initState();
    // Reset form state once after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(registrationFormProvider.notifier).state =
          RegistrationFormState();
    });
  }

  static bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  static bool _isValidPhone(String phone) {
    return RegExp(r'^\+?[1-9]\d{1,14}$').hasMatch(phone);
  }

  Future<void> _showSuccessDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[800],
          title: Text(
            'Registration Successful',
            style: GoogleFonts.oswald(color: Colors.white),
          ),
          content: Text(
            'Your account has been created successfully!',
            style: GoogleFonts.roboto(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushReplacementNamed('/home');
              },
              child: Text(
                'OK',
                style: GoogleFonts.roboto(color: Colors.red[200]),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final formNotifier = ref.read(registrationFormProvider.notifier);
    final authState = ref.watch(authUserProvider);
    final registrationForm = ref.watch(registrationFormProvider);

    try {
      if (authState.isLoading) {
        return const Scaffold(
          backgroundColor: Colors.black,
          body: Center(child: CircularProgressIndicator(color: Colors.white)),
        );
      }

      if (authState.value != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushReplacementNamed('/home');
        });
        return const Scaffold(
          backgroundColor: Colors.black,
          body: Center(child: CircularProgressIndicator(color: Colors.white)),
        );
      }

      // Validation checks
      final isEmailValid = _isValidEmail(registrationForm.email);
      final isPasswordValid = registrationForm.password.length >= 6;
      final doPasswordsMatch =
          registrationForm.password == registrationForm.confirmPassword;
      final isFullNameValid = registrationForm.fullName.isNotEmpty;
      final isPhoneValid =
          registrationForm.phone.isNotEmpty &&
          _isValidPhone(registrationForm.phone);
      final isAddressValid = registrationForm.address.isNotEmpty;
      final isFormValid =
          isEmailValid &&
          isPasswordValid &&
          doPasswordsMatch &&
          isFullNameValid &&
          isPhoneValid &&
          isAddressValid;

      // Debug validation state
      print('Validation State:');
      print('isEmailValid: $isEmailValid (email: ${registrationForm.email})');
      print(
        'isPasswordValid: $isPasswordValid (password length: ${registrationForm.password.length})',
      );
      print('doPasswordsMatch: $doPasswordsMatch');
      print(
        'isFullNameValid: $isFullNameValid (fullName: ${registrationForm.fullName})',
      );
      print('isPhoneValid: $isPhoneValid (phone: ${registrationForm.phone})');
      print(
        'isAddressValid: $isAddressValid (address: ${registrationForm.address})',
      );
      print('isFormValid: $isFormValid');
      print('isLoading: ${registrationForm.isLoading}');

      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            CustomAnimatedGrid(
              maxWidth: MediaQuery.of(context).size.width,
              maxHeight: MediaQuery.of(context).size.height,
            ),
            Center(
              child: SingleChildScrollView(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Create an Account',
                        style: GoogleFonts.oswald(
                          fontSize: 32,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Email Field
                      TextField(
                        onChanged: (value) => formNotifier.setEmail(value),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey[800],
                          labelText: 'Email',
                          labelStyle: TextStyle(color: Colors.grey[300]),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[600]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.red[200]!),
                          ),
                        ),
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      if (!isEmailValid)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            'Please enter a valid email address',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 16),
                      // Full Name Field
                      TextField(
                        onChanged: (value) => formNotifier.setFullName(value),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey[800],
                          labelText: 'Full Name',
                          labelStyle: TextStyle(color: Colors.grey[300]),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[600]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.red[200]!),
                          ),
                        ),
                        style: const TextStyle(color: Colors.white),
                      ),
                      if (!isFullNameValid)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            'Full name is required',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 16),
                      // Phone Field
                      TextField(
                        onChanged: (value) => formNotifier.setPhone(value),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey[800],
                          labelText: 'Phone Number',
                          labelStyle: TextStyle(color: Colors.grey[300]),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[600]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.red[200]!),
                          ),
                        ),
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.phone,
                      ),
                      if (!isPhoneValid)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            'Please enter a valid phone number',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 16),
                      // Address Field
                      TextField(
                        onChanged: (value) => formNotifier.setAddress(value),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey[800],
                          labelText: 'Address',
                          labelStyle: TextStyle(color: Colors.grey[300]),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[600]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.red[200]!),
                          ),
                        ),
                        style: const TextStyle(color: Colors.white),
                      ),
                      if (!isAddressValid)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            'Address is required',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 16),
                      // Password Field
                      TextField(
                        onChanged: (value) => formNotifier.setPassword(value),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey[800],
                          labelText: 'Password',
                          labelStyle: TextStyle(color: Colors.grey[300]),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[600]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.red[200]!),
                          ),
                        ),
                        style: const TextStyle(color: Colors.white),
                        obscureText: true,
                      ),
                      if (!isPasswordValid)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            'Password must be at least 6 characters',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 16),
                      // Confirm Password Field
                      TextField(
                        onChanged:
                            (value) => formNotifier.setConfirmPassword(value),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey[800],
                          labelText: 'Confirm Password',
                          labelStyle: TextStyle(color: Colors.grey[300]),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[600]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.red[200]!),
                          ),
                        ),
                        style: const TextStyle(color: Colors.white),
                        obscureText: true,
                      ),
                      if (!doPasswordsMatch)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            'Passwords do not match',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 24),
                      // Register Button
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[200],
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[600],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        onPressed:
                            registrationForm.isLoading || !isFormValid
                                ? null
                                : () async {
                                  print('Register button pressed');
                                  final success =
                                      await ref
                                          .read(
                                            registrationFormProvider.notifier,
                                          )
                                          .register();
                                  print('Registration result: $success');
                                  if (success && context.mounted) {
                                    final authState = ref.read(
                                      authUserProvider,
                                    );
                                    print(
                                      'authState.value: ${authState.value}',
                                    );
                                    if (authState.value == null) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Please check your email to confirm your account.',
                                          ),
                                        ),
                                      );
                                    } else {
                                      await _showSuccessDialog(context);
                                    }
                                  }
                                },
                        child: Text(
                          registrationForm.isLoading
                              ? 'Registering...'
                              : 'Register',
                          style: GoogleFonts.roboto(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (registrationForm.error != null)
                        Text(
                          registrationForm.error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: GoogleFonts.roboto(color: Colors.white),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pushNamed('/login');
                            },
                            child: Text(
                              'Login',
                              style: GoogleFonts.roboto(
                                color: Colors.redAccent[100],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } catch (e, stackTrace) {
      print('Exception in build method: $e');
      print('Stack trace: $stackTrace');
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'An error occurred while rendering the page.',
            style: TextStyle(color: Colors.red),
          ),
        ),
      );
    }
  }
}
