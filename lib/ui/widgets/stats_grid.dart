import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class StatsGrid extends StatelessWidget {
  const StatsGrid({
    super.key,
    required this.totalSongs,
    required this.totalCategories,
    required this.activeSongs,
    required this.loading,
  });

  final int totalSongs;
  final int totalCategories;
  final int activeSongs;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 650;
        return GridView.count(
          crossAxisCount: isWide ? 2 : 1,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: isWide ? 2.2 : 2.8,
          children: [
            _StatCard(
              label: 'Canciones Disponibles',
              value: loading
                  ? null
                  : (activeSongs == 0 ? totalSongs : activeSongs),
            ),
            _StatCard(
              label: 'Categorías',
              value: loading ? null : totalCategories,
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final int? value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 10),
          if (value == null)
            Container(
              width: 64,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
            )
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$value',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.accentMain,
                  fontSize: 40,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
