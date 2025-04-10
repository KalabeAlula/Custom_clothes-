import 'dart:typed_data';
import 'package:custom_ware_clothes/Web/features/Landing/LandingPageWeb.dart';
import 'package:custom_ware_clothes/presentation/shared/widgets/CustomWidget.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

class ClothingCustomizer extends StatefulWidget {
  const ClothingCustomizer({Key? key}) : super(key: key);

  @override
  _ClothingCustomizerState createState() => _ClothingCustomizerState();
}

class _ClothingCustomizerState extends State<ClothingCustomizer> {
  Uint8List? _imageBytes;
  String _clothingType = 't-shirt';
  double _imageTop = 100;
  double _imageLeft = 100;
  double _imageWidth = 100;
  double _imageHeight = 100;

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imageTop = 100;
        _imageLeft = 100;
        _imageWidth = 100;
        _imageHeight = 100;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No image selected',
            style: GoogleFonts.roboto(color: Colors.white),
          ),
          backgroundColor: Colors.black,
        ),
      );
    }
  }

  void _moveImage(double dx, double dy) {
    setState(() {
      _imageLeft = (_imageLeft + dx).clamp(0, 300 - _imageWidth);
      _imageTop = (_imageTop + dy).clamp(0, 400 - _imageHeight);
    });
  }

  void _resizeImage(double dSize) {
    setState(() {
      _imageWidth = (_imageWidth + dSize).clamp(50, 300);
      _imageHeight = (_imageHeight + dSize).clamp(50, 400);
    });
  }

  void _setClothingType(String type) {
    setState(() {
      _clothingType = type;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0.0,
        iconTheme: const IconThemeData(size: 25.0, color: Colors.white),
        title: Row(
          children: [
            const Spacer(flex: 4),
            TabsWeb("Home", route: '/'),
            const Spacer(),
            TabsWeb("Products", route: '/Products'),
            const Spacer(),
            TabsWeb("Clothing Customizer", route: '/ClothingCustomizer'),
            const Spacer(),
            TabsWeb("Contacts", route: '/contacts'),
          ],
        ),
      ),
      body: Stack(
        children: [
          CustomAnimatedGrid(
            maxWidth: screenWidth,
            maxHeight: screenHeight / 2,
          ),
          SingleChildScrollView(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 100),
                  _buildClothingTypeSelector(),
                  const SizedBox(height: 40),
                  _buildPreviewArea(),
                  const SizedBox(height: 40),
                  _buildControlPanel(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClothingTypeSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildTypeButton('T-shirt', 't-shirt'),
        const SizedBox(width: 40),
        _buildTypeButton('Hoodie', 'hoodie'),
      ],
    );
  }

  Widget _buildTypeButton(String label, String type) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _setClothingType(type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: _clothingType == type ? Colors.red : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.oswald(
              color: Colors.white,
              fontSize: 24,
              fontWeight:
                  _clothingType == type ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewArea() {
    return Container(
      width: 300,
      height: 400,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white54),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/simple1.jpg',
              fit: BoxFit.cover,
              color: Colors.white.withOpacity(0.1),
              colorBlendMode: BlendMode.modulate,
            ),
          ),
          if (_imageBytes != null)
            Positioned(
              top: _imageTop,
              left: _imageLeft,
              child: Image.memory(
                _imageBytes!,
                width: _imageWidth,
                height: _imageHeight,
                fit: BoxFit.contain,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildControlPanel() {
    return Column(
      children: [
        _buildIconButton(
          icon: Icons.upload,
          label: 'Upload Design',
          onPressed: _pickImage,
        ),
        const SizedBox(height: 30),
        if (_imageBytes != null) ...[
          _buildDirectionControls(),
          const SizedBox(height: 20),
          _buildSizeControls(),
        ],
      ],
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white54),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      ),
      icon: Icon(icon, size: 20),
      label: Text(label, style: GoogleFonts.roboto()),
      onPressed: onPressed,
    );
  }

  Widget _buildDirectionControls() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildControlButton(Icons.arrow_upward, () => _moveImage(0, -10)),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildControlButton(Icons.arrow_back, () => _moveImage(-10, 0)),
            const SizedBox(width: 60),
            _buildControlButton(Icons.arrow_forward, () => _moveImage(10, 0)),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildControlButton(Icons.arrow_downward, () => _moveImage(0, 10)),
          ],
        ),
      ],
    );
  }

  Widget _buildSizeControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildControlButton(Icons.zoom_out, () => _resizeImage(-10)),
        const SizedBox(width: 30),
        _buildControlButton(Icons.zoom_in, () => _resizeImage(10)),
      ],
    );
  }

  Widget _buildControlButton(IconData icon, VoidCallback onPressed) {
    return IconButton(
      icon: Icon(icon, color: Colors.white),
      iconSize: 32,
      onPressed: onPressed,
      hoverColor: Colors.red.withOpacity(0.2),
      splashRadius: 20,
    );
  }
}
