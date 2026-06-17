import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:georeminder/features/reminders/domain/entities/reminder_category.dart';
import 'package:georeminder/features/reminders/presentation/widgets/category_chip.dart';

void main() {
  testWidgets('CategoryChip renders label and icon', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CategoryChip(
            category: ReminderCategory.shopping,
            selected: true,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Shopping'), findsOneWidget);
    expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);
  });

  testWidgets('CategoryChip invokes onTap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CategoryChip(
            category: ReminderCategory.grocery,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(CategoryChip));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
