import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:fellow4u/features/auth/sign_in.dart';
import 'package:fellow4u/features/auth/services/auth_services.dart';
import 'package:fellow4u/routes/app_router.dart';

// Generate mock for AuthService
class MockAuthService extends Mock implements AuthService {}

void main() {
  late MockAuthService mockAuthService;

  setUp(() {
    mockAuthService = MockAuthService();
  });

  testWidgets('SignInScreen shows error for empty fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      Provider<AuthService>(
        create: (_) => mockAuthService,
        child: const MaterialApp(home: SignInScreen()),
      ),
    );

    await tester.tap(find.text('SIGN IN')); // Button text
    await tester.pump();

    expect(find.text('Please enter email and password'), findsOneWidget);
  });

  testWidgets('SignInScreen calls signIn and navigates on success', (
    WidgetTester tester,
  ) async {
    // Mock successful sign in using tester framework mocking
    when(
      mockAuthService.signIn(any<String>(), any<String>()),
    ).thenAnswer((invocation) => Future.value({'access_token': 'token'}));

    await tester.pumpWidget(
      Provider<AuthService>(
        create: (_) => mockAuthService,
        child: MaterialApp(
          home: const SignInScreen(),
          routes: {
            AppRouter.myTrips: (context) =>
                const Scaffold(body: Text('My Trips')),
          },
        ),
      ),
    );

    await tester.enterText(
      find.byType(TextField).at(0),
      'test@example.com',
    ); // Email field
    await tester.enterText(
      find.byType(TextField).at(1),
      'password',
    ); // Password field
    await tester.tap(find.text('SIGN IN'));
    await tester.pumpAndSettle();

    verify(mockAuthService.signIn('test@example.com', 'password')).called(1);
    expect(find.text('My Trips'), findsOneWidget);
  });

  // testWidgets('SignInScreen shows error on signIn failure', (WidgetTester tester) async {
  //   when(mockAuthService.signIn(any, any)).thenAnswer((_) async => null);

  //   await tester.pumpWidget(
  //     Provider<AuthService>(
  //       create: (_) => mockAuthService,
  //       child: const MaterialApp(home: SignInScreen()),
  //     ),
  //   );

  //   await tester.enterText(find.byType(TextField).at(0), 'test@example.com');
  //   await tester.enterText(find.byType(TextField).at(1), 'password');
  //   await tester.tap(find.text('SIGN IN'));
  //   await tester.pump();

  //   expect(find.text('Invalid email or password'), findsOneWidget);
  // });
}
