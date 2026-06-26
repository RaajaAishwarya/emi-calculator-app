import 'package:flutter_test/flutter_test.dart';
import 'package:emi_app/main.dart';

void main() {
  testWidgets('EMI Calculator UI Test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const EMIApp());

    // Verify that the app title is present
    expect(find.text('PRO EMI Calculator'), findsAtLeast(1));

    // Verify that "EMI Calculator" header is present
    expect(find.text('EMI Calculator'), findsOneWidget);

    // Verify default Loan Amount is shown in a TextField (as part of the slider row)
    // The default is 1000000
    expect(find.text('1000000'), findsOneWidget);

    // Verify Monthly EMI result is calculated (default for 10L, 10%, 5yr is 21247)
    expect(find.text('₹21247'), findsOneWidget);
  });
}
