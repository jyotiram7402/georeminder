import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

enum ReminderCategory {
  shopping('shopping', 'Shopping', Icons.shopping_bag_outlined),
  grocery('grocery', 'Grocery', Icons.local_grocery_store_outlined),
  hardware('hardware', 'Hardware', Icons.handyman_outlined),
  office('office', 'Office', Icons.work_outline),
  medical('medical', 'Medical', Icons.medical_services_outlined),
  personal('personal', 'Personal', Icons.person_outline),
  travel('travel', 'Travel', Icons.flight_takeoff_outlined),
  other('other', 'Other', Icons.label_outline);

  final String id;
  final String label;
  final IconData icon;

  const ReminderCategory(this.id, this.label, this.icon);

  Color get color => AppColors.categoryColors[id] ?? AppColors.primary;

  static ReminderCategory fromId(String id) {
    return ReminderCategory.values.firstWhere(
      (c) => c.id == id,
      orElse: () => ReminderCategory.other,
    );
  }
}
