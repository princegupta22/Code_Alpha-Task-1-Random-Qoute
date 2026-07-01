import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:random_qoute/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: RandomQuoteApp()),
    );
    expect(find.byType(RandomQuoteApp), findsOneWidget);
  });
}
