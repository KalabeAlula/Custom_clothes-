import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: item.product.imageUrl,
                width: MediaQuery.of(context).size.width > 600 ? 60 : 40,
                height: MediaQuery.of(context).size.width > 600 ? 60 : 40,
                fit: BoxFit.cover,
                placeholder:
                    (context, url) => Container(
                      width: MediaQuery.of(context).size.width > 600 ? 60 : 40,
                      height: MediaQuery.of(context).size.width > 600 ? 60 : 40,
                      color: Colors.grey[300],
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                errorWidget:
                    (context, url, error) => Container(
                      width: MediaQuery.of(context).size.width > 600 ? 60 : 40,
                      height: MediaQuery.of(context).size.width > 600 ? 60 : 40,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported, size: 20),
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
