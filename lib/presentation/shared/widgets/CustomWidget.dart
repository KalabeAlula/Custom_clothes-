import 'package:custom_ware_clothes/CustomizationStateModel.dart';
import 'package:custom_ware_clothes/model/supabase_tables.dart';
import 'package:custom_ware_clothes/provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';
import 'dart:async';

import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

class CustomAnimatedGrid extends StatelessWidget {
  final double maxWidth;
  final double maxHeight;

  const CustomAnimatedGrid({
    Key? key,
    required this.maxWidth,
    required this.maxHeight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: CustomTopHalfGrid()),
        Positioned.fill(
          child: AnimatedGridLines(maxWidth: maxWidth, maxHeight: maxHeight),
        ),
      ],
    );
  }
}

class CustomTopHalfGrid extends StatelessWidget {
  const CustomTopHalfGrid({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: GridPainter(), child: Container());
  }
}

class GridPainter extends CustomPainter {
  final double gridSpacing = 100;
  final Paint _gridPaint =
      Paint()
        ..color = Colors.white.withOpacity(0.1)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final halfHeight = size.height / 2;

    for (double x = 0; x < size.width; x += gridSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, halfHeight), _gridPaint);
    }

    for (double y = 0; y <= halfHeight; y += gridSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), _gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AnimatedGridLines extends StatefulWidget {
  final double maxWidth;
  final double maxHeight;

  const AnimatedGridLines({
    Key? key,
    required this.maxWidth,
    required this.maxHeight,
  }) : super(key: key);

  @override
  _AnimatedGridLinesState createState() => _AnimatedGridLinesState();
}

class _AnimatedGridLinesState extends State<AnimatedGridLines>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<int> _horizontalLines;
  late List<int> _verticalLines;
  final Random _random = Random();
  final double gridSpacing = 100;
  final int _numberOfLines = 8;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _initializeLines();
  }

  void _initializeLines() {
    _horizontalLines = [];
    _verticalLines = [];
    while (_horizontalLines.length < _numberOfLines / 2) {
      final lineIndex = _random.nextInt(
        (widget.maxHeight / gridSpacing).floor() + 1,
      );
      if (!_horizontalLines.contains(lineIndex)) {
        _horizontalLines.add(lineIndex);
      }
    }
    while (_verticalLines.length < _numberOfLines / 2) {
      final lineIndex = _random.nextInt(
        (widget.maxWidth / gridSpacing).floor() + 1,
      );
      if (!_verticalLines.contains(lineIndex)) {
        _verticalLines.add(lineIndex);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: GridLinePainter(
            horizontalLines: _horizontalLines,
            verticalLines: _verticalLines,
            animationValue: _controller.value,
            gridSpacing: gridSpacing,
            maxWidth: widget.maxWidth,
            maxHeight: widget.maxHeight,
          ),
        );
      },
    );
  }
}

class GridLinePainter extends CustomPainter {
  final List<int> horizontalLines;
  final List<int> verticalLines;
  final double animationValue;
  final double gridSpacing;
  final double maxWidth;
  final double maxHeight;

  GridLinePainter({
    required this.horizontalLines,
    required this.verticalLines,
    required this.animationValue,
    required this.gridSpacing,
    required this.maxWidth,
    required this.maxHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;

    LinearGradient _createSmoothGradient(double animationValue) {
      const int numColorStops = 10;
      List<Color> colors = [];
      List<double> stops = [];

      for (int i = 0; i <= numColorStops; i++) {
        double t = i / numColorStops;
        double sinValue = sin((animationValue + t) * 2 * pi);
        double normalizedSinValue = (sinValue + 1) / 2;
        Color color =
            Color.lerp(
              Colors.blue.withOpacity(0.1),
              Colors.red.withOpacity(0.4),
              normalizedSinValue,
            )!;
        colors.add(color);
        stops.add(t);
      }
      return LinearGradient(
        colors: colors,
        stops: stops,
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
    }

    for (final lineIndex in horizontalLines) {
      final y = lineIndex * gridSpacing;
      final gradient = _createSmoothGradient(animationValue);
      paint.shader = gradient.createShader(Rect.fromLTRB(0, y, maxWidth, y));
      canvas.drawLine(Offset(0, y), Offset(maxWidth, y), paint);
    }

    for (final lineIndex in verticalLines) {
      final x = lineIndex * gridSpacing;
      final gradient = _createSmoothGradient(animationValue);
      paint.shader = gradient.createShader(Rect.fromLTRB(x, 0, x, maxHeight));
      canvas.drawLine(Offset(x, 0), Offset(x, maxHeight), paint);
    }
  }

  @override
  bool shouldRepaint(covariant GridLinePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.horizontalLines != horizontalLines ||
        oldDelegate.verticalLines != verticalLines;
  }
}

class AnimatedTextWidget extends StatefulWidget {
  final List<String> words;
  final TextStyle textStyle;
  final int typingSpeed;
  final int deletingSpeed;
  final int pauseDuration;

  const AnimatedTextWidget({
    Key? key,
    required this.words,
    required this.textStyle,
    this.typingSpeed = 150,
    this.deletingSpeed = 75,
    this.pauseDuration = 1500,
  }) : super(key: key);

  @override
  _AnimatedTextWidgetState createState() => _AnimatedTextWidgetState();
}

class _AnimatedTextWidgetState extends State<AnimatedTextWidget>
    with TickerProviderStateMixin {
  int _wordIndex = 0;
  String _displayText = '';
  bool _isDeleting = false;
  Timer? _timer;

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    // Animation controller for the gradient animation.
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    _startTyping();
  }

  void _startTyping() {
    _isDeleting = false;
    final currentWord = widget.words[_wordIndex];
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: widget.typingSpeed), (
      timer,
    ) {
      if (_displayText.length < currentWord.length) {
        setState(() {
          _displayText = currentWord.substring(0, _displayText.length + 1);
        });
      } else {
        _isDeleting = true;
        timer.cancel();
        _timer = Timer(
          Duration(milliseconds: widget.pauseDuration),
          _startDeleting,
        );
      }
    });
  }

  void _startDeleting() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: widget.deletingSpeed), (
      timer,
    ) {
      if (_displayText.isNotEmpty) {
        setState(() {
          _displayText = _displayText.substring(0, _displayText.length - 1);
        });
      } else {
        _isDeleting = false;
        timer.cancel();
        _wordIndex = (_wordIndex + 1) % widget.words.length;
        _startTyping();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color1 = Colors.blue;
    final color2 = Colors.red;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final animationValue = _animationController.value;
        final gradient = LinearGradient(
          colors: [
            Color.lerp(color1, color2, (sin(animationValue * 2 * pi) + 1) / 2)!,
            Color.lerp(
              color2,
              color1,
              (sin((animationValue + 0.5) * 2 * pi) + 1) / 2,
            )!,
          ],
          stops: const [0.0, 1.0],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );

        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return gradient.createShader(bounds);
          },
          child: Text(_displayText, style: widget.textStyle),
        );
      },
    );
  }
}

class ExampleCard extends StatelessWidget {
  final ExampleData item;
  const ExampleCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        color: Colors.white.withOpacity(0.05),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withOpacity(0.4),
        child: InkWell(
          onTap: () {
            // Handle card tap
          },
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'Mona Sans',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.description,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[300],
                    fontFamily: 'Mona Sans',
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    item.imagePath, // or 'assets/images/${item.title.toLowerCase().replaceAll(' ', '_')}.png' for Approach 1
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 200,
                        color: Colors.grey,
                        child: const Center(child: Text('Image not found')),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Data model for the examples
class ExampleData {
  final String title;
  final String description;
  final String imagePath;

  ExampleData({
    required this.title,
    required this.description,
    required this.imagePath,
  });
}

// Dummy data for the ListWheelScrollView
final List<ExampleData> _exampleData = [
  ExampleData(
    title: 'Custom T-Shirt',
    description: 'Design your own T-shirt with unique patterns and text.',
    imagePath: 'assets/images/custom_t-shirt.png',
  ),
  ExampleData(
    title: 'Hoodie Creator',
    description: 'Create personalized hoodies with various colors and designs.',
    imagePath: 'assets/images/hoodie_creator.png',
  ),
  ExampleData(
    title: 'Mug Designer',
    description: 'Print your favorite photos or quotes on custom mugs.',
    imagePath: 'assets/images/mug_designer.png',
  ),
  ExampleData(
    title: 'Tote Bag Maker',
    description: 'Design eco-friendly tote bags with custom graphics.',
    imagePath: 'assets/images/tote_bag_maker.png',
  ),
  ExampleData(
    title: 'Phone Case Designer',
    description: 'Create unique phone cases that reflect your style.',
    imagePath: 'assets/images/phone_case_designer.png',
  ),
  ExampleData(
    title: 'Pillow Designer',
    description: 'Design custom pillows for your home.',
    imagePath: 'assets/images/pillow_designer.png',
  ),
  ExampleData(
    title: 'Hat Designer',
    description: 'Design custom hats for your home.',
    imagePath: 'assets/images/hat_designer.png',
  ),
  ExampleData(
    title: 'Sweater Designer',
    description: 'Design custom sweaters for your home.',
    imagePath: 'assets/images/sweater_designer.png',
  ),
];

class HorizontalWheelScroll extends StatelessWidget {
  final List<ExampleData> items;
  final double itemExtent;
  final double containerHeight;

  const HorizontalWheelScroll({
    Key? key,
    required this.items,
    this.itemExtent = 250,
    this.containerHeight = 600,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Rotating the ListWheelScrollView makes it horizontal.
    return SizedBox(
      height: containerHeight,
      child: RotatedBox(
        quarterTurns: 1,
        child: ListWheelScrollView.useDelegate(
          physics: const FixedExtentScrollPhysics(),
          itemExtent: itemExtent,
          diameterRatio: 9,
          childDelegate: ListWheelChildBuilderDelegate(
            builder: (context, index) {
              if (index < 0 || index >= items.length) return null;
              final item = items[index];
              return RotatedBox(
                quarterTurns: -1,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  width: itemExtent,
                  child: ExampleCard(item: item),
                ),
              );
            },
            childCount: items.length,
          ),
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final bool isSelected;
  final VoidCallback onSelect;

  const ProductCard({
    required this.product,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSelect,
      child: Card(
        color: isSelected ? Colors.red[200] : Colors.grey[800],
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.checkroom,
              size: 50,
              color: Colors.white,
            ), // Placeholder icon
            const SizedBox(height: 10),
            Text(
              product.name,
              style: GoogleFonts.oswald(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}

// Color Picker Widget
class ColorPicker extends StatelessWidget {
  final List<Color> colors;
  final Color? selectedColor;
  final ValueChanged<Color> onColorSelected;

  const ColorPicker({
    required this.colors,
    required this.selectedColor,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children:
          colors.map((color) {
            return GestureDetector(
              onTap: () => onColorSelected(color),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color:
                        selectedColor == color
                            ? Colors.white
                            : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }
}

Widget buildCard({required Widget child}) {
  return Card(
    color: Colors.grey[850],
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    elevation: 4,
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
}

Widget buildProductDropdown(WidgetRef ref, List<Product> products) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Product Type:',
        style: TextStyle(
          fontFamily: 'Mona Sans',
          color: Colors.white,
          fontSize: 20,
        ),
      ),
      const SizedBox(height: 8),
      DropdownButton<Product>(
        value: ref.watch(selectedProductProvider),
        isExpanded: true,
        dropdownColor: Colors.grey[800],
        style: const TextStyle(fontFamily: 'Mona Sans', color: Colors.white),
        items:
            products
                .map(
                  (product) => DropdownMenuItem(
                    value: product,
                    child: Text(product.name),
                  ),
                )
                .toList(),
        onChanged:
            (product) =>
                ref.read(selectedProductProvider.notifier).state = product,
        underline: Container(),
      ),
    ],
  );
}

// Widget buildColorDropdown(WidgetRef ref) {
//   final colors = ['Red', 'Blue', 'Green', 'Yellow', 'Black'];
//   final selectedColorName =
//       ref.watch(selectedColorProvider) != null
//           ? colorNameFromColor(ref.watch(selectedColorProvider)!)
//           : 'Red';

//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       const Text(
//         'Color:',
//         style: TextStyle(
//           fontFamily: 'Mona Sans',
//           color: Colors.white,
//           fontSize: 20,
//         ),
//       ),
//       const SizedBox(height: 8),
//       DropdownButton<String>(
//         value: selectedColorName,
//         isExpanded: true,
//         dropdownColor: Colors.grey[800],
//         style: const TextStyle(fontFamily: 'Mona Sans', color: Colors.white),
//         items:
//             colors
//                 .map(
//                   (color) => DropdownMenuItem(value: color, child: Text(color)),
//                 )
//                 .toList(),
//         onChanged:
//             (value) =>
//                 ref
//                     .read(selectedColorProvider.notifier)
//                     .state = colorFromString(value!),
//         underline: Container(),
//       ),
//     ],
//   );
// }

// String colorNameFromColor(Color color) {
//   if (color == Colors.red) return 'Red';
//   if (color == Colors.blue) return 'Blue';
//   if (color == Colors.green) return 'Green';
//   if (color == Colors.yellow) return 'Yellow';
//   if (color == Colors.black) return 'Black';
//   return 'Red';
// }

// Widget buildSizeDropdown(WidgetRef ref) {
//   final sizes = ['S', 'M', 'L', 'XL', 'XXL'];
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       const Text(
//         'Size:',
//         style: TextStyle(
//           fontFamily: 'Mona Sans',
//           color: Colors.white,
//           fontSize: 20,
//         ),
//       ),
//       const SizedBox(height: 8),
//       DropdownButton<String>(
//         value: ref.watch(selectedSizeProvider),
//         isExpanded: true,
//         dropdownColor: Colors.grey[800],
//         style: const TextStyle(fontFamily: 'Mona Sans', color: Colors.white),
//         items:
//             sizes
//                 .map((size) => DropdownMenuItem(value: size, child: Text(size)))
//                 .toList(),
//         onChanged:
//             (value) => ref.read(selectedSizeProvider.notifier).state = value,
//         underline: Container(),
//       ),
//     ],
//   );
// }

Widget buildQuantityField(WidgetRef ref, TextEditingController controller) {
  return TextField(
    controller: controller,
    keyboardType: TextInputType.number,
    decoration: InputDecoration(
      labelText: 'Quantity',
      labelStyle: TextStyle(color: Colors.grey[200]),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.shade600),
        borderRadius: BorderRadius.circular(8),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white),
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    style: const TextStyle(fontFamily: 'Mona Sans', color: Colors.white),
    onChanged:
        (value) =>
            ref.read(quantityProvider.notifier).state =
                int.tryParse(value) ?? 1,
  );
}

Widget buildLogoUpload(WidgetRef ref) {
  final customizationState = ref.watch(customizationProvider);
  return Column(
    children: [
      ElevatedButton(
        onPressed: () => pickImage(ref),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text('Upload Logo'),
      ),
      const SizedBox(height: 8),
      if (customizationState.imageBytes != null)
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(customizationState.imageBytes!, height: 100),
        ),
    ],
  );
}

Widget buildProductPreviews(WidgetRef ref, Product? product, Color? color) {
  final customizationState = ref.watch(customizationProvider);
  return Column(
    children: [
      const Text(
        'Product Preview',
        style: TextStyle(
          fontFamily: 'Mona Sans',
          color: Colors.grey,
          fontSize: 20,
        ),
      ),
      const SizedBox(height: 8),
      if (product != null && color != null)
        Container(
          width: 300,
          height: 400,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white54),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.network(
                  getProductImageUrl(product, color),
                  fit: BoxFit.cover,
                  color: Colors.white.withOpacity(0.1),
                  colorBlendMode: BlendMode.modulate,
                ),
              ),
              if (customizationState.imageBytes != null)
                Positioned(
                  top: customizationState.top,
                  left: customizationState.left,
                  child: Image.memory(
                    customizationState.imageBytes!,
                    width: customizationState.width,
                    height: customizationState.height,
                    fit: BoxFit.contain,
                  ),
                ),
            ],
          ),
        ),
    ],
  );
}

// Widget buildAddToCartButton(
//   BuildContext context,
//   WidgetRef ref,
//   Product? product,
//   Color? color,
//   String? size,
//   int quantity,
// ) {
//   return Center(
//     child: ElevatedButton(
//       onPressed: () {
//         if (product != null && color != null && size != null) {
//           ref
//               .read(cartProvider.notifier)
//               .addToCart(product, size, quantity, color);
//           showSuccessDialog(context);
//         }
//       },
//       style: ElevatedButton.styleFrom(
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//         padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//       ),
//       child: const Text(
//         'Add to Cart',
//         style: TextStyle(fontFamily: 'Mona Sans', fontSize: 18),
//       ),
//     ),
//   );
// }

Color colorFromString(String colorName) {
  switch (colorName.toLowerCase()) {
    case 'red':
      return Colors.red;
    case 'blue':
      return Colors.blue;
    case 'green':
      return Colors.green;
    case 'yellow':
      return Colors.yellow;
    case 'black':
      return Colors.black;
    default:
      return Colors.white;
  }
}

String getProductImageUrl(Product product, Color color) {
  return '${product.imageUrl}/${color.value.toRadixString(16)}.jpg';
}

Future<void> pickImage(WidgetRef ref) async {
  final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
  if (pickedFile != null) {
    final bytes = await pickedFile.readAsBytes();
    ref.read(customizationProvider.notifier).setImage(bytes);
  }
}

void showSuccessDialog(BuildContext context) {
  showDialog(
    context: context,
    builder:
        (context) => AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text(
            'Added to Cart',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Item successfully added to your cart',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'OK',
                style: TextStyle(color: Colors.blueAccent),
              ),
            ),
          ],
        ),
  );
}

Widget buildControlPanel(WidgetRef ref) {
  final customizationState = ref.watch(customizationProvider);
  if (customizationState.imageBytes == null) return const SizedBox.shrink();

  return Column(
    children: [
      buildDirectionControls(ref),
      const SizedBox(height: 20),
      buildSizeControls(ref),
    ],
  );
}

Widget buildDirectionControls(WidgetRef ref) {
  return Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          buildControlButton(
            Icons.arrow_upward,
            () => ref.read(customizationProvider.notifier).moveImage(0, -10),
          ),
        ],
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          buildControlButton(
            Icons.arrow_back,
            () => ref.read(customizationProvider.notifier).moveImage(-10, 0),
          ),
          const SizedBox(width: 60),
          buildControlButton(
            Icons.arrow_forward,
            () => ref.read(customizationProvider.notifier).moveImage(10, 0),
          ),
        ],
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          buildControlButton(
            Icons.arrow_downward,
            () => ref.read(customizationProvider.notifier).moveImage(0, 10),
          ),
        ],
      ),
    ],
  );
}

Widget buildSizeControls(WidgetRef ref) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      buildControlButton(
        Icons.zoom_out,
        () => ref.read(customizationProvider.notifier).resizeImage(-10),
      ),
      const SizedBox(width: 30),
      buildControlButton(
        Icons.zoom_in,
        () => ref.read(customizationProvider.notifier).resizeImage(10),
      ),
    ],
  );
}

Widget buildControlButton(IconData icon, VoidCallback onPressed) {
  return IconButton(
    icon: Icon(icon, color: Colors.white),
    iconSize: 32,
    onPressed: onPressed,
    hoverColor: Colors.red.withOpacity(0.2),
    splashRadius: 20,
  );
}
