import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:first_flutter_app/main.dart';

void main() {
  testWidgets('Add a todo item', (WidgetTester tester) async {
    // Build the app and trigger a frame
    await tester.pumpWidget(const MyApp());

    // Verify initial placeholder text
    expect(find.text('No items yet. Add one!'), findsOneWidget);

    // Enter text in the TextField and press Add
    await tester.enterText(find.byType(TextField), 'Buy milk');
    await tester.tap(find.text('Add'));
    await tester.pump();

    // Verify the item appears in the list
    expect(find.text('Buy milk'), findsOneWidget);
  });
}
