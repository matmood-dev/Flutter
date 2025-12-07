import 'package:flutter_test/flutter_test.dart';

import 'package:first_flutter_app/main.dart';

void main() {
  testWidgets('Playlist shows sample tracks', (WidgetTester tester) async {
    // Build the app and trigger a frame
    await tester.pumpWidget(const AzaPlayerApp());
    await tester.pumpAndSettle();

    // Verify sample tracks appear in the playlist
    expect(find.text('Sample Aza 1'), findsOneWidget);
    expect(find.text('Sample Aza 2'), findsOneWidget);
    expect(find.text('Sample Aza 3'), findsOneWidget);
  });
}
