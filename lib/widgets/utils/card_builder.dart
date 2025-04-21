import 'package:flutter/material.dart';

Widget buildCard({required Widget child}) {
  return Card(
    color: Colors.grey[850],
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    elevation: 4,
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
}
