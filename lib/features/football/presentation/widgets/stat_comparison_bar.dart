import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class StatComparisonBar extends StatelessWidget {
  final String title;
  final double team1Value;
  final double team2Value;
  final String? team1DisplayValue;
  final String? team2DisplayValue;

  const StatComparisonBar({
    super.key,
    required this.title,
    required this.team1Value,
    required this.team2Value,
    this.team1DisplayValue,
    this.team2DisplayValue,
  });

  @override
  Widget build(BuildContext context) {
    final double total = team1Value + team2Value;
    final double team1Ratio = total == 0 ? 0.5 : team1Value / total;
    final double team2Ratio = total == 0 ? 0.5 : team2Value / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              team1DisplayValue ?? team1Value.toStringAsFixed(0),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
            Text(
              team2DisplayValue ?? team2Value.toStringAsFixed(0),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: (team1Ratio * 100).toInt(),
              child: Container(
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(4),
                    bottomLeft: Radius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 2),
            Expanded(
              flex: (team2Ratio * 100).toInt(),
              child: Container(
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(4),
                    bottomRight: Radius.circular(4),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
