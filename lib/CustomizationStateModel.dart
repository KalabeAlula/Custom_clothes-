import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CustomizationState {
  final Uint8List? imageBytes;
  final double top;
  final double left;
  final double width;
  final double height;

  CustomizationState({
    this.imageBytes,
    this.top = 100,
    this.left = 100,
    this.width = 100,
    this.height = 100,
  });

  CustomizationState copyWith({
    Uint8List? imageBytes,
    double? top,
    double? left,
    double? width,
    double? height,
  }) {
    return CustomizationState(
      imageBytes: imageBytes ?? this.imageBytes,
      top: top ?? this.top,
      left: left ?? this.left,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }
}

class CustomizationNotifier extends StateNotifier<CustomizationState> {
  CustomizationNotifier() : super(CustomizationState());

  void setImage(Uint8List bytes) {
    state = state.copyWith(
      imageBytes: bytes,
      top: 100,
      left: 100,
      width: 100,
      height: 100,
    );
  }

  void moveImage(double dx, double dy) {
    state = state.copyWith(
      left: (state.left + dx).clamp(0, 300 - state.width),
      top: (state.top + dy).clamp(0, 400 - state.height),
    );
  }

  void resizeImage(double dSize) {
    state = state.copyWith(
      width: (state.width + dSize).clamp(50, 300),
      height: (state.height + dSize).clamp(50, 400),
    );
  }
}

final customizationProvider =
    StateNotifierProvider<CustomizationNotifier, CustomizationState>((ref) {
      return CustomizationNotifier();
    });
