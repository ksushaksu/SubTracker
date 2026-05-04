import 'package:flutter_test/flutter_test.dart';
import 'package:subtracker/main.dart';

void main() {
  testWidgets('App starts', (WidgetTester tester) async {
    await tester.pumpWidget(const SubTrackerApp());
    expect(find.text('SubTracker'), findsOneWidget);
  });
}
