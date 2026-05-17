import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.value,
    this.interactive = false,
    this.onChanged,
    this.size = 20.0,
  });

  final int? value; // 1–5, or null = not rated
  final bool interactive;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final starValue = i + 1;
        final filled = value != null && starValue <= value!;
        final icon = filled ? Icons.star : Icons.star_border;

        if (interactive) {
          return GestureDetector(
            onTap: () => onChanged?.call(starValue),
            child: Icon(icon, color: color, size: size),
          );
        }
        return Icon(icon, color: color, size: size);
      }),
    );
  }
}
