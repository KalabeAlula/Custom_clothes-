import 'package:custom_ware_clothes/model/order.dart';
import 'package:custom_ware_clothes/model/customLogo.dart';

/// Combines an Order with its associated CustomLogo (if any)
/// Used for displaying paid orders in the admin panel with logo information
class PaidOrderWithLogo {
  final Order order;
  final CustomLogo? logo;

  const PaidOrderWithLogo({required this.order, this.logo});

  /// Returns true if this order has an associated custom logo
  bool get hasLogo => logo != null;

  /// Returns the total number of items across all order items
  int get totalItems => order.items.fold(0, (sum, item) => sum + item.quantity);

  /// Returns true if this is a large order (more than 50 items)
  /// Large orders may have remaining balance requirements
  bool get isLargeOrder => totalItems > 50;

  /// Returns a formatted string for logo position display
  /// Format: "X: {x}, Y: {y}" or "N/A" if no logo
  String get logoPositionDisplay =>
      logo != null
          ? 'X: ${logo!.positionX?.toStringAsFixed(1) ?? 'N/A'}, Y: ${logo!.positionY?.toStringAsFixed(1) ?? 'N/A'}'
          : 'N/A';

  /// Returns a formatted string for logo dimensions display
  /// Format: "{width}x{height}" or "N/A" if no logo
  String get logoDimensionsDisplay =>
      logo != null
          ? '${logo!.width?.toStringAsFixed(0) ?? 'N/A'}x${logo!.height?.toStringAsFixed(0) ?? 'N/A'}'
          : 'N/A';

  /// Returns the transaction reference (Chapa or Telebirr)
  String? get transactionReference => order.chapaTxRef ?? order.teleBirrTxRef;

  /// Returns a formatted payment method display string
  String get paymentMethodDisplay {
    if (order.paymentMethod.toLowerCase() == 'chapa') {
      return 'Chapa';
    } else if (order.paymentMethod.toLowerCase() == 'telebirr') {
      return 'Telebirr';
    }
    return order.paymentMethod;
  }

  /// Creates a copy of this object with optional new values
  PaidOrderWithLogo copyWith({Order? order, CustomLogo? logo}) {
    return PaidOrderWithLogo(
      order: order ?? this.order,
      logo: logo ?? this.logo,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaidOrderWithLogo &&
        other.order.id == order.id &&
        other.logo?.id == logo?.id;
  }

  @override
  int get hashCode => order.id.hashCode ^ (logo?.id.hashCode ?? 0);

  @override
  String toString() {
    return 'PaidOrderWithLogo(orderId: ${order.id}, hasLogo: $hasLogo, totalItems: $totalItems)';
  }
}
