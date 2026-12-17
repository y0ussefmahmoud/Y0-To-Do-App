// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../l10n/app_localizations.dart';

part 'task_category.g.dart';

/// Predefined task categories supported by the application.
@HiveType(typeId: 2)
enum TaskCategory {
  @HiveField(0)
  work,
  @HiveField(1)
  personal,
  @HiveField(2)
  study,
  @HiveField(3)
  health,
  @HiveField(4)
  general,
  @HiveField(5)
  shopping,
  @HiveField(6)
  entertainment,
}

/// Parses a string into a matching [TaskCategory], falling back to [TaskCategory.general].
TaskCategory taskCategoryFromString(String value) {
  try {
    return TaskCategory.values.firstWhere(
      (category) => category.name.toLowerCase() == value.toLowerCase(),
    );
  } catch (e) {
    return TaskCategory.general;
  }
}

/// Extension providing display utilities, icons, and theme colors for [TaskCategory].
extension TaskCategoryExtension on TaskCategory {
  /// Returns the localized category title using active AppLocalizations.
  String localizedName(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    switch (this) {
      case TaskCategory.work:
        return l10n.categoryWork;
      case TaskCategory.personal:
        return l10n.categoryPersonal;
      case TaskCategory.study:
        return l10n.categoryStudy;
      case TaskCategory.health:
        return l10n.categoryHealth;
      case TaskCategory.general:
        return l10n.categoryGeneral;
      case TaskCategory.shopping:
        return l10n.categoryShopping;
      case TaskCategory.entertainment:
        return l10n.categoryEntertainment;
    }
  }

  /// Default English display name for fallback rendering.
  String get displayName {
    switch (this) {
      case TaskCategory.work:
        return 'Work';
      case TaskCategory.personal:
        return 'Personal';
      case TaskCategory.study:
        return 'Study';
      case TaskCategory.health:
        return 'Health';
      case TaskCategory.general:
        return 'General';
      case TaskCategory.shopping:
        return 'Shopping';
      case TaskCategory.entertainment:
        return 'Entertainment';
    }
  }

  /// Distinct icon associated with this category.
  IconData get icon {
    switch (this) {
      case TaskCategory.work:
        return Icons.work;
      case TaskCategory.personal:
        return Icons.person;
      case TaskCategory.study:
        return Icons.school;
      case TaskCategory.health:
        return Icons.favorite;
      case TaskCategory.general:
        return Icons.category;
      case TaskCategory.shopping:
        return Icons.shopping_cart;
      case TaskCategory.entertainment:
        return Icons.movie;
    }
  }

  /// Distinct brand color associated with this category.
  Color get color {
    switch (this) {
      case TaskCategory.work:
        return const Color(0xFF3B82F6); // Blue
      case TaskCategory.personal:
        return const Color(0xFF8B5CF6); // Purple
      case TaskCategory.study:
        return const Color(0xFF10B981); // Green
      case TaskCategory.health:
        return const Color(0xFFEF4444); // Red
      case TaskCategory.general:
        return const Color(0xFF6B7280); // Gray
      case TaskCategory.shopping:
        return const Color(0xFFF59E0B); // Amber
      case TaskCategory.entertainment:
        return const Color(0xFFEC4899); // Pink
    }
  }

  /// Returns the category identifier string.
  String toStringValue() {
    return name;
  }
}
