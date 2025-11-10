import 'package:flutter/material.dart';

class RatingWidget extends StatelessWidget {
  final double rating;
  final double starSize;
  final bool showNumber;
  final Color? color;

  const RatingWidget({
    super.key,
    required this.rating,
    this.starSize = 20,
    this.showNumber = true,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(5, (index) {
          return Icon(
            index < rating.floor()
                ? Icons.star
                : index < rating
                    ? Icons.star_half
                    : Icons.star_border,
            size: starSize,
            color: color ?? Colors.amber,
          );
        }),
        if (showNumber) ...[
          const SizedBox(width: 8),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              fontSize: starSize * 0.7,
              fontWeight: FontWeight.bold,
              color: color ?? Colors.amber[700],
            ),
          ),
        ],
      ],
    );
  }
}

class RatingInputWidget extends StatefulWidget {
  final Function(double) onRatingChanged;
  final double initialRating;

  const RatingInputWidget({
    super.key,
    required this.onRatingChanged,
    this.initialRating = 0,
  });

  @override
  State<RatingInputWidget> createState() => _RatingInputWidgetState();
}

class _RatingInputWidgetState extends State<RatingInputWidget> {
  late double _rating;

  @override
  void initState() {
    super.initState();
    _rating = widget.initialRating;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return GestureDetector(
          onTap: () {
            setState(() {
              _rating = index + 1.0;
            });
            widget.onRatingChanged(_rating);
          },
          child: Icon(
            index < _rating.floor()
                ? Icons.star
                : Icons.star_border,
            size: 40,
            color: Colors.amber,
          ),
        );
      }),
    );
  }
}

