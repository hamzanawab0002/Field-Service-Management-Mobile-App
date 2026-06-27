import 'package:flutter_test/flutter_test.dart';
import 'package:field_service_app/main.dart';

void main() {
  testWidgets('App should render Login Screen on start', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FieldServiceApp());

    // Verify that the login screen is present
    expect(find.text('Login'), findsWidgets);
  });
}
