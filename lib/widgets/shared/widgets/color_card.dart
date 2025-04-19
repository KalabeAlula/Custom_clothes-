import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/model/color_mapping.dart';

class ColorCard extends StatelessWidget {
  final ColorMapping colorMapping;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ColorCard({
    Key? key,
    required this.colorMapping,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.grey[800],
      child: ListTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: colorMapping.color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.white, width: 1),
          ),
        ),
        title: Text(
          colorMapping.colorName,
          style: const TextStyle(color: Colors.white),
        ),
        subtitle: Text(
          '#${colorMapping.color.value.toRadixString(16).substring(2).toUpperCase()}',
          style: TextStyle(color: Colors.grey[400]),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
