import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../l10n/app_localizations.dart';
import '../models/task_category.dart';

/// Categories are stored as English keys — they index the colour map, they go
/// to the model in the prompt, and they are already in every existing user's
/// documents — so only the display name is translated. A category the user
/// typed themselves is shown exactly as they typed it.
String categoryLabel(String name, L l) => switch (name.toLowerCase()) {
      'university' => l.categoryUniversity,
      'work' => l.categoryWork,
      'personal' => l.categoryPersonal,
      _ => name,
    };

/// Resolve a category color from the user's category list (falls back to brand).
Color colorForCategory(String name, List<TaskCategory> categories) {
  for (final c in categories) {
    if (c.name.toLowerCase() == name.toLowerCase()) {
      return AppColors.fromHex(c.colorHex);
    }
  }
  // Stable fallback color derived from the name.
  return AppColors.categoryPalette[name.hashCode.abs() %
      AppColors.categoryPalette.length];
}

/// Small colored pill showing a category name.
class CategoryChip extends StatelessWidget {
  const CategoryChip({super.key, required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            categoryLabel(name, L.of(context)),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
