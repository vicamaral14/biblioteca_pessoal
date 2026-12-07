import 'package:flutter/material.dart';

class RatingStarsWidget extends StatelessWidget {
  final double rating;
  final ValueChanged<double>? onRatingChanged;
  final double size;

  const RatingStarsWidget({
    super.key,
    required this.rating,
    this.onRatingChanged,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    final bool isInteractive = onRatingChanged != null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final double starValue = (index + 1).toDouble();
        final bool isFilled = rating >= starValue;
        final IconData icon = isFilled ? Icons.star_rounded : Icons.star_border_rounded;

        final starIcon = Icon(
          icon,
          size: size,
          color: isFilled ? Colors.amber.shade700 : Colors.grey.shade500,
        );

        if (!isInteractive) {
          return Padding(
            padding: const EdgeInsets.only(right: 2),
            child: starIcon,
          );
        }

        return IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: BoxConstraints(minWidth: size + 6, minHeight: size + 6),
          tooltip: 'Avaliar com ${starValue.toInt()} estrela(s)',
          onPressed: () {
            // Permite zerar a nota se tocar novamente na mesma estrela cheia
            if (rating == starValue) {
              onRatingChanged!(0.0);
            } else {
              onRatingChanged!(starValue);
            }
          },
          icon: starIcon,
        );
      }),
    );
  }
}