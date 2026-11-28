import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:card_game/main.dart';

void main() {
  testWidgets('Marriage app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MarriageApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
