import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';

/// Created by Balaji Malathi on 3/7/2024 at 5:03 AM.
class Avatar extends StatelessWidget {
  final double size;
  final String imageUrl;
  final String fallbackText;
  final TextStyle? fallbackTextStyle;

  const Avatar({
    super.key,
    required this.imageUrl,
    required this.fallbackText,
    this.size = 40,
    this.fallbackTextStyle,
  });

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Container(
        width: size,
        height: size,
        color: context.colors.primaryContainer,
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          width: size,
          height: size,
          errorBuilder:
              (context, error, stackTrace) => Center(
                child: Text(
                  fallbackText,
                  style:
                      fallbackTextStyle ??
                      TextStyle(
                        fontSize: size * 0.4,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                ),
              ),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(child: CircularProgressIndicator(strokeWidth: 2));
          },
        ),
      ),
    );
  }
}
