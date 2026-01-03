import 'package:custom_ware_clothes/model/order.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

// Conditional import for web
import 'csv_export_web.dart'
    if (dart.library.io) 'csv_export_io.dart'
    as platform_export;

/// Service for exporting transaction data to CSV format
class CsvExportService {
  /// Generates CSV content from a list of orders
  static String generateCsv(List<Order> orders) {
    final buffer = StringBuffer();

    // CSV Header
    buffer.writeln(
      'Order ID,Date,Customer Name,Email,Shipping Address,Items Count,Total Price (ETB),Payment Method,Payment Status,Order Status,Transaction Ref',
    );

    // CSV Rows
    for (final order in orders) {
      final row = [
        _escapeCsvField(order.id),
        _formatDate(order.orderDate),
        _escapeCsvField(order.fullName),
        _escapeCsvField(order.email),
        _escapeCsvField(order.shippingAddress ?? 'N/A'),
        order.items.length.toString(),
        order.totalPrice.toStringAsFixed(2),
        _escapeCsvField(order.paymentMethod),
        _escapeCsvField(order.paymentStatus),
        _escapeCsvField(order.status),
        _escapeCsvField(order.chapaTxRef ?? order.teleBirrTxRef ?? 'N/A'),
      ];
      buffer.writeln(row.join(','));
    }

    return buffer.toString();
  }

  /// Generates detailed CSV with order items expanded
  static String generateDetailedCsv(List<Order> orders) {
    final buffer = StringBuffer();

    // CSV Header
    buffer.writeln(
      'Order ID,Date,Customer Name,Email,Shipping Address,Item Name,Item Size,Item Quantity,Item Price,Total Price (ETB),Payment Method,Payment Status,Order Status,Transaction Ref',
    );

    // CSV Rows - one row per order item
    for (final order in orders) {
      for (final item in order.items) {
        final row = [
          _escapeCsvField(order.id),
          _formatDate(order.orderDate),
          _escapeCsvField(order.fullName),
          _escapeCsvField(order.email),
          _escapeCsvField(order.shippingAddress ?? 'N/A'),
          _escapeCsvField(item.name),
          _escapeCsvField(item.size),
          item.quantity.toString(),
          item.price.toStringAsFixed(2),
          order.totalPrice.toStringAsFixed(2),
          _escapeCsvField(order.paymentMethod),
          _escapeCsvField(order.paymentStatus),
          _escapeCsvField(order.status),
          _escapeCsvField(order.chapaTxRef ?? order.teleBirrTxRef ?? 'N/A'),
        ];
        buffer.writeln(row.join(','));
      }
    }

    return buffer.toString();
  }

  /// Downloads the CSV file
  static Future<bool> downloadCsv(String csvContent, String filename) async {
    try {
      if (kIsWeb) {
        platform_export.downloadCsvWeb(csvContent, filename);
        return true;
      } else {
        return await platform_export.downloadCsvNative(csvContent, filename);
      }
    } catch (e) {
      return false;
    }
  }

  /// Escapes a field for CSV format
  static String _escapeCsvField(String field) {
    if (field.contains(',') || field.contains('"') || field.contains('\n')) {
      return '"${field.replaceAll('"', '""')}"';
    }
    return field;
  }

  /// Formats date for CSV
  static String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
