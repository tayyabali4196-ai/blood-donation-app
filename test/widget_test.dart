import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:blood_donation_app/features/auth/signup.dart';

void main() {
  testWidgets('SignUp screen displays correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SignUpScreen(),
        ),
      ),
    );

    // Verify that the sign up screen displays correctly
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Join our blood donation community'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(4)); // Name, Email, Phone, Password fields initially
    expect(find.text('I want to be a donor'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);
    expect(find.text('No'), findsOneWidget);
  });

  testWidgets('Donor fields appear when Yes is selected', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SignUpScreen(),
        ),
      ),
    );

    // Tap on "Yes" for donor selection
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();

    // Verify that donor-specific fields appear
    expect(find.text('Last Donation Date'), findsOneWidget);
  });
}
