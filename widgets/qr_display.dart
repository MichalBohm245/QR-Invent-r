import 'package:flutter/material.dart';

class QrDisplay extends StatelessWidget {
  final String data;
  final double size;
  final Color? backgroundColor;

  const QrDisplay({
    super.key,
    required this.data,
    this.size = 200,
    this.backgroundColor,
  });

  String _qrImageUrl() {
    final int px = size.round();
    final encoded = Uri.encodeComponent(data);

    return 'https://api.qrserver.com/v1/create-qr-code/?size=${px}x$px&format=png&data=$encoded';
  }

  @override
  Widget build(BuildContext context) {
    final url = _qrImageUrl();
    return Container(
      color: backgroundColor ?? Colors.white,
      padding: const EdgeInsets.all(6),
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.contain,

        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return SizedBox(
            width: size,
            height: size,
            child: Center(
              child: SizedBox(
                width: size * 0.25,
                height: size * 0.25,
                child: const CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {

          return Container(
            width: size,
            height: size,
            color: backgroundColor ?? Colors.white,
            alignment: Alignment.center,
            child: Text(
              data,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          );
        },
      ),
    );
  }
}
