import 'package:flutter_test/flutter_test.dart';
import 'package:ai_extractor/main.dart';

void main() {
  testWidgets('App initializes successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const DocExtractApp());
    expect(find.text('DocExtract '), findsOneWidget);
  });
}
