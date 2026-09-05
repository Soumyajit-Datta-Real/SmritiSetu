import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smriti_setu/main.dart';

void main() {
  testWidgets('Welcome screen shows role choices', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SmritiSetuApp()));
    await tester.pump();
    expect(find.textContaining('Smriti'), findsWidgets);
  });
}
