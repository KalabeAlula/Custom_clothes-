import 'package:custom_ware_clothes/model/example_data.dart';
import 'package:flutter/material.dart';

import 'example_card.dart';

class HorizontalWheelScroll extends StatefulWidget {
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
  _HorizontalWheelScrollState createState() => _HorizontalWheelScrollState();
}

class _HorizontalWheelScrollState extends State<HorizontalWheelScroll> {
  late FixedExtentScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = FixedExtentScrollController();
    if (mounted) {
      // Start from the middle card
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final middleIndex = (widget.items.length - 1) ~/ 2;
        _scrollController.jumpToItem(middleIndex);
      });
    }
  }

  @override
  void dispose() {
    print("HorizontalWheelScroll disposing...");
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!mounted) {
      print("HorizontalWheelScroll build aborted - not mounted");
      return const SizedBox.shrink();
    }
    return SizedBox(
      height: widget.containerHeight,
      child: RotatedBox(
        quarterTurns: 1,
        child: ListWheelScrollView.useDelegate(
          controller: _scrollController,
          physics: const FixedExtentScrollPhysics(),
          itemExtent: widget.itemExtent,
          diameterRatio: 9,
            childDelegate: ListWheelChildBuilderDelegate(
              builder: (context, index) {
                if (!mounted) {
                  print("ListWheelChildBuilder skipped - not mounted");
                  return null;
                }
                
                // Infinite loop logic
                final effectiveIndex = index % widget.items.length;
                final item = widget.items[effectiveIndex];
                
                return RotatedBox(
                  quarterTurns: -1,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    width: widget.itemExtent,
                    child: ExampleCard(item: item),
                  ),
                );
              },
              // No childCount to allow infinite scrolling
            ),
        ),
      ),
    );
  }
}
