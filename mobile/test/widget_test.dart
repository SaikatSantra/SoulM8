import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:soulm8_app/app/app.dart';
import 'package:soulm8_app/features/auth/presentation/login_screen.dart';
import 'package:soulm8_app/features/auth/presentation/register_screen.dart';

void main() {
  testWidgets('Navigating from LoginScreen to RegisterScreen succeeds',
      (WidgetTester tester) async {
    FlutterSecureStorage.setMockInitialValues({});

    await tester.pumpWidget(
      const ProviderScope(
        child: Soulm8App(),
      ),
    );

    // Let splash auth check and animations settle
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Private Soulm8 Sanctuary'), findsOneWidget);

    final createAccountFinder = find.text('Create Your Account 💕');
    expect(createAccountFinder, findsOneWidget);

    await tester.ensureVisible(createAccountFinder);
    await tester.pumpAndSettle();
    await tester.tap(createAccountFinder);
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.text('Create Your Sanctuary 💖'), findsOneWidget);
    expect(find.text('Create Account 💖'), findsOneWidget);

    // Also test Back navigation returns cleanly to LoginScreen
    final backFinder = find.text('Back');
    await tester.ensureVisible(backFinder);
    await tester.tap(backFinder);
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
