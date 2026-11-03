import 'package:flutter_test/flutter_test.dart';
import 'package:emlak_imparatorlugu/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const EmlakImparatorluguApp());
    expect(find.byType(EmlakImparatorluguApp), findsOneWidget);
  });
}
