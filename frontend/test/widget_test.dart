import 'package:flutter_test/flutter_test.dart';
import 'package:resumereading_app/main.dart';

void main() {
  testWidgets('App renders test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ResumeParserApp());
    expect(find.byType(ResumeParserApp), findsOneWidget);
  });
}
