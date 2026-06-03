import 'package:flutter/material.dart';

import '../../domain/enums/task_category.dart';
import 'category_label.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({
    required this.selectedCategory,
    required this.onSelected,
    super.key,
  });

  final TaskCategory? selectedCategory;
  final ValueChanged<TaskCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final category = TaskCategory.values[index];
          return ChoiceChip(
            label: Text(category.label(context)),
            selected: selectedCategory == category,
            onSelected: (selected) => onSelected(selected ? category : null),
          );
        },
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemCount: TaskCategory.values.length,
      ),
    );
  }
}
