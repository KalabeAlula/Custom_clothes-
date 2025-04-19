import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/Provider/color_mappings_provider.dart';
import 'package:custom_ware_clothes/model/cartItem.dart';
import 'package:custom_ware_clothes/widgets/utils/currency_formatter.dart';

class CartItemRow extends ConsumerWidget {
  final CartItem item;
  final bool showImage;

  const CartItemRow({Key? key, required this.item, this.showImage = true})
    : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorLookup = ref.watch(colorNameProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          if (showImage)
            Container(
              width: MediaQuery.of(context).size.width > 600 ? 60 : 40,
              height: MediaQuery.of(context).size.width > 600 ? 60 : 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: NetworkImage(item.product.imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          if (showImage) const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  'Size: ${item.size} | Color: ${colorLookup.getColorName(item.color)}',
                  style: TextStyle(color: Colors.grey[800], fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '${item.quantity} x ${CurrencyFormatter.formatCurrency(item.price)}',
            style: const TextStyle(color: Colors.black),
          ),
        ],
      ),
    );
  }
}
