import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:custom_ware_clothes/Core/image_optimization_service.dart';

class ImageUploadSection extends StatefulWidget {
  final String? initialImageUrl;
  final Function(String) onImageUploaded;
  final String nameForImageFile;
  final bool isLoading;

  const ImageUploadSection({
    Key? key,
    this.initialImageUrl,
    required this.onImageUploaded,
    required this.nameForImageFile,
    required this.isLoading,
  }) : super(key: key);

  @override
  _ImageUploadSectionState createState() => _ImageUploadSectionState();
}

class _ImageUploadSectionState extends State<ImageUploadSection> {
  File? _imageFile;
  Uint8List? _imageBytes;
  String? _imageUrl;
  bool _isLoading = false;
  final ImageOptimizationService _imageOptimizationService =
      ImageOptimizationService();

  @override
  void initState() {
    super.initState();
    _imageUrl = widget.initialImageUrl;
    _isLoading = widget.isLoading;
  }

  @override
  void didUpdateWidget(ImageUploadSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLoading != widget.isLoading) {
      setState(() {
        _isLoading = widget.isLoading;
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final fileName =
          '${widget.nameForImageFile.toLowerCase().replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.jpg';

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

        // Notify parent
        widget.onImageUploaded(publicUrl);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image optimized and uploaded successfully'),
          ),
        );
      } catch (e) {
        setState(() => _isLoading = false);
        String errorMessage = 'Error uploading image: $e';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
}
