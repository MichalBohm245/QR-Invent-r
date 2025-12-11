import 'package:flutter/material.dart';
import 'package:qr_sorter/models/item.dart';

class ItemIcon extends StatelessWidget {
  final Item item;
  final double size;
  final Color? color;

  const ItemIcon({
    Key? key,
    required this.item,
    this.size = 20,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {

    final family = (item.iconFontFamily?.trim().isNotEmpty ?? false)
        ? item.iconFontFamily
        : 'MaterialIcons';

    return Icon(
      IconData(item.iconCodePoint, fontFamily: family),
      size: size,
      color: color,
    );
  }
}
