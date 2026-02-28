import 'package:flutter_test/flutter_test.dart';

import 'package:playtime/main.dart';

void main() {
  testWidgets('App renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const PlaytimeApp());
    await tester.pumpAndSettle();

    expect(find.text('Playtime'), findsOneWidget);
  });
}
