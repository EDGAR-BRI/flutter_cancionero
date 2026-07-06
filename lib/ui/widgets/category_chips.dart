import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class CategoryChips extends StatefulWidget {
  const CategoryChips({super.key, required this.categories});

  final List<String> categories;

  @override
  State<CategoryChips> createState() => _CategoryChipsState();
}

class _CategoryChipsState extends State<CategoryChips> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: widget.categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = index == _selected;
          return ChoiceChip(
            label: Text(widget.categories[index]),
            selected: isSelected,
            onSelected: (_) => setState(() => _selected = index),
            labelStyle: TextStyle(
              color: isSelected ? AppColors.accentMain : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
            backgroundColor: AppColors.bgSecondary,
            selectedColor: AppColors.accentMain.withValues(alpha: 0.12),
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.08),
            ),
          );
        },
      ),
    );
  }
}
