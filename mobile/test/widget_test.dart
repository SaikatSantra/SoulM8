import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:soulm8_app/app/app.dart';
import 'package:soulm8_app/app/theme.dart';
import 'package:soulm8_app/features/auth/presentation/login_screen.dart';
import 'package:soulm8_app/features/auth/presentation/register_screen.dart';
import 'package:soulm8_app/features/auth/presentation/verify_otp_screen.dart';
import 'package:soulm8_app/features/profile/presentation/profile_screen.dart';
import 'package:soulm8_app/features/settings/presentation/settings_screen.dart';
import 'package:soulm8_app/features/ai_companion/presentation/touch_and_play_dialog.dart';

Future<void> _pumpFrames(
  WidgetTester tester, {
  int count = 6,
  Duration step = const Duration(milliseconds: 250),
}) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(step);
  }
}

void main() {
  testWidgets('Navigating from LoginScreen to RegisterScreen succeeds',
      (WidgetTester tester) async {
    FlutterSecureStorage.setMockInitialValues({});

    await tester.pumpWidget(
      const ProviderScope(
        child: Soulm8App(),
      ),
    );

    // Let splash auth check, router redirect, and entry animations settle
    await _pumpFrames(tester, count: 10);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Private Soulm8 Sanctuary'), findsOneWidget);

    final createAccountFinder = find.text('Create Your Account 💕');
    expect(createAccountFinder, findsOneWidget);

    await tester.ensureVisible(createAccountFinder);
    await _pumpFrames(tester, count: 2);
    await tester.tap(createAccountFinder);
    await _pumpFrames(tester, count: 8);

    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.text('Create Your Sanctuary 💖'), findsOneWidget);
    expect(find.text('Create Account 💖'), findsOneWidget);

    // Also test Back navigation returns cleanly to LoginScreen
    final backFinder = find.text('Back');
    await tester.ensureVisible(backFinder);
    await _pumpFrames(tester, count: 2);
    await tester.tap(backFinder);
    await _pumpFrames(tester, count: 8);

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('SettingsScreen renders persona, mode, slider, and sign out',
      (WidgetTester tester) async {
    FlutterSecureStorage.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: Soulm8Theme.glassTheme,
          home: const SettingsScreen(),
        ),
      ),
    );

    await _pumpFrames(tester, count: 6);

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Response Style'), findsOneWidget);
    expect(find.text('Relationship Mode'), findsOneWidget);
    expect(find.text('Response Expressiveness'), findsOneWidget);
    expect(find.text('Gentle Haptic Feedback'), findsOneWidget);
    expect(find.text('Moments & Gallery'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);
  });

  testWidgets('VerifyOtpScreen renders 6 digit boxes and Verify Now CTA',
      (WidgetTester tester) async {
    FlutterSecureStorage.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: Soulm8Theme.glassTheme,
          home: const VerifyOtpScreen(
            email: 'demo@gmail.com',
            maskedEmail: 'de***@gmail.com',
            purpose: 'REGISTER',
          ),
        ),
      ),
    );

    await _pumpFrames(tester, count: 6);

    expect(find.text('Verify your account'), findsOneWidget);
    expect(find.text('Verify Now'), findsOneWidget);
    expect(find.text('Back to login'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(6));
  });

  testWidgets('ProfileScreen Play with me opens interactive Touch & Play popup',
      (WidgetTester tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    tester.view.physicalSize = const Size(720, 1544);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: Soulm8Theme.glassTheme,
          home: const ProfileScreen(),
        ),
      ),
    );

    await _pumpFrames(tester, count: 6);

    final playBtn = find.text('Play with me');
    expect(playBtn, findsOneWidget);
    await tester.ensureVisible(playBtn);
    await tester.tap(playBtn);
    await _pumpFrames(tester, count: 6);

    expect(find.byType(TouchAndPlayDialog), findsOneWidget);
    expect(find.text('Touch & Play'), findsOneWidget);
    expect(find.text('♀ Female'), findsOneWidget);
    expect(find.text('♂ Male'), findsOneWidget);
    expect(find.text('👤 Front'), findsOneWidget);
    expect(find.text('👤 Back'), findsOneWidget);

    // Tap Left Shoulder on Front view in compact dual display
    await tester.tap(find.bySemanticsLabel('Left Shoulder').first);
    await _pumpFrames(tester, count: 4);

    // Switch to Male body model & voice
    await tester.tap(find.text('♂ Male'));
    await _pumpFrames(tester, count: 4);
    expect(find.textContaining('Male'), findsWidgets);

    // Tap Back view and trigger Upper Back touch reaction
    await tester.tap(find.text('👤 Back'));
    await _pumpFrames(tester, count: 4);
    await tester.tap(find.bySemanticsLabel('Upper Back').first);
    await _pumpFrames(tester, count: 4);

    // Toggle voice independently
    await tester.tap(find.textContaining('Voice:'));
    await _pumpFrames(tester, count: 4);
    expect(find.textContaining('Female voice active!'), findsWidgets);

    // Trigger Interactive Fun celebration wave
    await tester.tap(find.textContaining('Interactive'));
    await _pumpFrames(tester, count: 4);
    expect(find.textContaining('sparkle'), findsWidgets);

    // Close Touch & Play and verify Customize Companion modal (Image, Name, Age, Gender, no presets)
    await tester.tap(find.byIcon(Icons.close_rounded));
    await _pumpFrames(tester, count: 4);

    final customizeBtn =
        find.text('Customize Partner (Image, Name, Age, Gender)');
    await tester.ensureVisible(customizeBtn);
    await tester.tap(customizeBtn);
    await _pumpFrames(tester, count: 4);

    expect(find.text('Customize Companion'), findsOneWidget);
    expect(find.text('Companion Name'), findsOneWidget);
    expect(find.text('Companion Age'), findsOneWidget);
    expect(find.text('Companion Gender'), findsOneWidget);
    expect(find.text('Female 👩'), findsOneWidget);
    expect(find.text('Male 👨'), findsOneWidget);
    expect(find.text('Trans 🏳️‍⚧️'), findsOneWidget);
    expect(find.text('Choose Image from Gallery'), findsOneWidget);
    expect(find.text('Or Select a Preset Look'), findsNothing);
  });
}
