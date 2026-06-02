import 'package:flutter_test/flutter_test.dart';
import 'package:bishkek_air/app.dart';

void main() {
  testWidgets('CleanAir app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CleanAirApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('CleanAir KG'), findsOneWidget);
  });
}
