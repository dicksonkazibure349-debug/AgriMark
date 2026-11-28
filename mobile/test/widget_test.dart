import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/main.dart';

void main() {
  testWidgets('AgriMark app opens successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const AgriMarkApp());

    expect(find.text('AgriMark'), findsWidgets);
    expect(find.text('Soko'), findsOneWidget);
  });
}