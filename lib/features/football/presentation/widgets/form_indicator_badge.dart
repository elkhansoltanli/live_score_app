import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class FormIndicatorBadge extends StatelessWidget {
  final String result; // 'W', 'D', 'L'

  const FormIndicatorBadge({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    switch (result.toUpperCase()) {
      case 'W':
        bgColor = AppColors.secondary; // Green
        break;
      case 'D':
        bgColor = AppColors.tertiary; // Yellow
        break;
      case 'L':
        bgColor = AppColors.error; // Red
        break;
      default:
        bgColor = AppColors.surfaceVariant;
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        result.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class FormIndicatorRow extends StatelessWidget {
  final String formString; // e.g. 'W,W,D,L,W'

  const FormIndicatorRow({super.key, required this.formString});

  @override
  Widget build(BuildContext context) {
    final results = formString.split(',').where((e) => e.isNotEmpty).toList();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: results.map((r) {
        return Padding(
          padding: const EdgeInsets.only(right: 4.0),
          child: FormIndicatorBadge(result: r.trim()),
        );
      }).toList(),
    );
  }
}
