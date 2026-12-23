import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/screens/login_screen.dart';
import 'package:kottra_app/screens/scan/scan_screen.dart';
import 'package:kottra_app/services/auth_service.dart';
import 'package:kottra_app/services/qr_image_service.dart';
import 'package:kottra_app/theme/locale_controller.dart';
import 'package:kottra_app/view_models/login_view_model.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAuthService implements AuthServiceBase {
  FakeAuthService({
    this.onEmailPasswordSignIn,
    this.onGoogleSignIn,
    this.onAppleSignIn,
    this.onTokenSignIn,
  });

  Future<void> Function(String email, String password)? onEmailPasswordSignIn;
  Future<bool> Function()? onGoogleSignIn;
  Future<bool> Function()? onAppleSignIn;
  Future<void> Function(String token)? onTokenSignIn;

  int emailPasswordLoginCalls = 0;

  @override
  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    emailPasswordLoginCalls++;
    await onEmailPasswordSignIn?.call(email, password);
  }

  @override
  Future<bool> signInWithGoogle() async =>
      await onGoogleSignIn?.call() ?? true;

  @override
  Future<bool> signInWithApple() async =>
      await onAppleSignIn?.call() ?? true;

  @override
  Future<void> signInWithEmployeeToken(String loginToken) async =>
      onTokenSignIn?.call(loginToken);

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> signOut() async {}
}

class FakeQrImageService implements QrImageServiceBase {
  FakeQrImageService(this.read);

  final Future<List<String>?> Function() read;

  @override
  Future<List<String>?> pickAndRead() => read();
}

/// No camera in tests: permission is denied, and codes are fed in instead.
void _denyCamera(WidgetTester tester) {
  const MethodChannel camera = MethodChannel(
    'dev.steenbakker.mobile_scanner/scanner/method',
  );
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    camera,
    (MethodCall call) async => switch (call.method) {
      'state' => 2,
      'request' => false,
      _ => null,
    },
  );
  addTearDown(() => messenger.setMockMethodCallHandler(camera, null));
}

GoRouter _createRouter({
  required LoginViewModel viewModel,
  QrImageServiceBase? qrImageService,
  bool showGoogle = true,
  bool showApple = true,
}) {
  return GoRouter(
    initialLocation: '/login',
    routes: <RouteBase>[
      GoRoute(
        path: '/login',
        builder: (BuildContext context, GoRouterState state) {
          return LoginScreen(
            viewModel: viewModel,
            qrImageService: qrImageService,
            showGoogle: showGoogle,
            showApple: showApple,
          );
        },
      ),
      GoRoute(
        path: '/main',
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Home Page'));
        },
      ),
    ],
  );
}

Widget _app(
  LoginViewModel viewModel, {
  String language = 'en',
  QrImageServiceBase? qrImageService,
  bool showGoogle = true,
  bool showApple = true,
}) {
  return MaterialApp.router(
    locale: Locale(language),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: _createRouter(
      viewModel: viewModel,
      qrImageService: qrImageService,
      showGoogle: showGoogle,
      showApple: showApple,
    ),
  );
}

void main() {
  testWidgets('navigates to home after email login succeeds', (
    WidgetTester tester,
  ) async {
    final FakeAuthService authService = FakeAuthService();
    final LoginViewModel viewModel = LoginViewModel(authService: authService);

    await tester.pumpWidget(_app(viewModel));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(authService.emailPasswordLoginCalls, 1);
    expect(find.text('Home Page'), findsOneWidget);

    viewModel.dispose();
  });

  testWidgets('shows an error message when email login fails', (
    WidgetTester tester,
  ) async {
    final FakeAuthService authService = FakeAuthService(
      onEmailPasswordSignIn: (String email, String password) async {
        throw FirebaseAuthException(code: 'wrong-password');
      },
    );
    final LoginViewModel viewModel = LoginViewModel(authService: authService);

    await tester.pumpWidget(_app(viewModel));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'wrong-password');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Wrong email or password. Try again.'), findsOneWidget);
    expect(find.text('Home Page'), findsNothing);

    viewModel.dispose();
  });

  testWidgets('keyboard action moves to the password, then logs in', (
    WidgetTester tester,
  ) async {
    final FakeAuthService authService = FakeAuthService();
    final LoginViewModel viewModel = LoginViewModel(authService: authService);
    await tester.pumpWidget(_app(viewModel));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    final TextField password = tester.widget(find.byType(TextField).at(1));
    expect(password.focusNode!.hasFocus, isTrue);
    expect(authService.emailPasswordLoginCalls, 0);

    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();
    expect(authService.emailPasswordLoginCalls, 1);
    expect(find.text('Home Page'), findsOneWidget);

    viewModel.dispose();
  });

  testWidgets('pastes a token and logs in with it, in Khmer', (
    WidgetTester tester,
  ) async {
    String? usedToken;
    final LoginViewModel viewModel = LoginViewModel(
      authService: FakeAuthService(
        onTokenSignIn: (String token) async => usedToken = token,
      ),
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async => call.method == 'Clipboard.getData'
          ? <String, dynamic>{'text': ' aB3_-x '}
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(_app(viewModel, language: 'km'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Token'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('បិទភ្ជាប់'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ចូលប្រើ'));
    await tester.pumpAndSettle();
    expect(usedToken, 'aB3_-x');

    viewModel.dispose();
  });

  testWidgets('scans a QR code and logs in with its token', (
    WidgetTester tester,
  ) async {
    const String token = 'aB3_-xaB3_-xaB3_-xaB3_-xaB3_-x12';
    final List<String> usedTokens = <String>[];
    final LoginViewModel viewModel = LoginViewModel(
      authService: FakeAuthService(
        onTokenSignIn: (String token) async => usedTokens.add(token),
      ),
    );
    _denyCamera(tester);
    void scan(String text) => tester
        .widget<MobileScanner>(find.byType(MobileScanner))
        .onDetect!(BarcodeCapture(barcodes: <Barcode>[Barcode(rawValue: text)]));

    await tester.pumpWidget(_app(viewModel));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Token'));
    await tester.pumpAndSettle();
    final Finder button = find.text('Scan QR code');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    scan('kottra-attendance:store-1');
    await tester.pump();
    expect(find.textContaining("That's not a login QR code"), findsOneWidget);
    expect(usedTokens, isEmpty);

    scan(token);
    await tester.pumpAndSettle();
    expect(usedTokens, <String>[token]);
    expect(find.text('Home Page'), findsOneWidget);

    viewModel.dispose();
  });

  testWidgets('uploads a QR image from the scan screen', (
    WidgetTester tester,
  ) async {
    const String token = 'aB3_-xaB3_-xaB3_-xaB3_-xaB3_-x12';
    final List<String> usedTokens = <String>[];
    Future<List<String>?> Function() read = () async => null;
    final LoginViewModel viewModel = LoginViewModel(
      authService: FakeAuthService(
        onTokenSignIn: (String token) async => usedTokens.add(token),
      ),
    );
    _denyCamera(tester);
    await tester.pumpWidget(
      _app(viewModel, qrImageService: FakeQrImageService(() => read())),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Token'));
    await tester.pumpAndSettle();
    final Finder button = find.text('Upload QR image');
    expect(button, findsNothing);
    await tester.ensureVisible(find.text('Scan QR code'));
    await tester.tap(find.text('Scan QR code'));
    await tester.pumpAndSettle();

    // Choosing nothing is not an error.
    final Finder error = find.textContaining('No login QR code found');
    await tester.tap(button);
    await tester.pump();
    expect(error, findsNothing);

    // Neither another code nor an unreadable image logs in.
    for (final Future<List<String>?> Function() bad in [
      () async => <String>['kottra-attendance:store-1'],
      () async => throw UnsupportedError('simulator'),
    ]) {
      read = bad;
      await tester.tap(button);
      await tester.pump();
      expect(error, findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      expect(error, findsNothing);
    }
    expect(usedTokens, isEmpty);

    read = () async => <String>['EMP-001', token];
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(usedTokens, <String>[token]);
    expect(find.text('Home Page'), findsOneWidget);

    viewModel.dispose();
  });

  testWidgets('check-in scanning does not accept uploaded photos', (
    WidgetTester tester,
  ) async {
    _denyCamera(tester);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ScanScreen(
          title: 'Check in',
          instruction: 'Scan',
          validate: (_) => null,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Scan'), findsOneWidget);
    expect(find.byIcon(Icons.image_outlined), findsNothing);
  });

  testWidgets('Google login: closing it stays here, finishing it goes home', (
    WidgetTester tester,
  ) async {
    bool finishes = false;
    final LoginViewModel viewModel = LoginViewModel(
      authService: FakeAuthService(onGoogleSignIn: () async => finishes),
    );
    await tester.pumpWidget(_app(viewModel));
    await tester.pumpAndSettle();

    final Finder button = find.text('Continue with Google');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(button, findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsNothing);

    finishes = true;
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Home Page'), findsOneWidget);

    viewModel.dispose();
  });

  testWidgets('Apple login is offered on iOS, for store users only', (
    WidgetTester tester,
  ) async {
    final LoginViewModel viewModel = LoginViewModel(
      authService: FakeAuthService(),
    );
    await tester.pumpWidget(_app(viewModel));
    await tester.pumpAndSettle();
    final Finder button = find.text('Continue with Apple');
    await tester.tap(find.text('Token'));
    await tester.pumpAndSettle();
    expect(button, findsNothing);

    await tester.tap(find.text('Email'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Home Page'), findsOneWidget);

    viewModel.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Apple login is not offered on Android', (
    WidgetTester tester,
  ) async {
    final LoginViewModel viewModel = LoginViewModel(
      authService: FakeAuthService(),
    );
    await tester.pumpWidget(_app(viewModel));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Apple'), findsNothing);
    expect(find.text('Continue with Google'), findsOneWidget);

    viewModel.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('without Google and Apple, only email login is offered', (
    WidgetTester tester,
  ) async {
    final LoginViewModel viewModel = LoginViewModel(
      authService: FakeAuthService(),
    );
    await tester.pumpWidget(
      _app(viewModel, showGoogle: false, showApple: false),
    );
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.text('Continue with Apple'), findsNothing);
    expect(find.text('or'), findsNothing);
    expect(find.text('Log in'), findsOneWidget);

    await tester.tap(find.text('Token'));
    await tester.pumpAndSettle();
    expect(find.text('or'), findsOneWidget);

    viewModel.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Google is not offered for token login', (
    WidgetTester tester,
  ) async {
    final LoginViewModel viewModel = LoginViewModel(
      authService: FakeAuthService(),
    );
    await tester.pumpWidget(_app(viewModel));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Token'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsNothing);

    viewModel.dispose();
  });

  testWidgets('forgot password confirms where the link was sent', (
    WidgetTester tester,
  ) async {
    final LoginViewModel viewModel = LoginViewModel(
      authService: FakeAuthService(),
    );
    await tester.pumpWidget(_app(viewModel));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('If user@example.com has'), findsOneWidget);

    viewModel.dispose();
  });

  testWidgets('labels the controls for screen readers', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final LoginViewModel viewModel = LoginViewModel(
      authService: FakeAuthService(),
    );
    await tester.pumpWidget(_app(viewModel));
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(
      tester.getSemantics(find.text('Token')),
      isSemantics(label: 'Token', isButton: true, isSelected: false),
    );
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Hide password'), findsOneWidget);

    viewModel.dispose();
    handle.dispose();
  });

  testWidgets('the language button switches the app language', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await LocaleController.instance.setLocale(const Locale('km'));
    final LoginViewModel viewModel = LoginViewModel(
      authService: FakeAuthService(),
    );
    await tester.pumpWidget(_app(viewModel, language: 'km'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(LocaleController.instance.locale, const Locale('en'));
    await LocaleController.instance.setLocale(const Locale('km'));

    viewModel.dispose();
  });

  for (final Size size in const <Size>[Size(320, 568), Size(360, 640)]) {
    testWidgets('error and button fit on a $size phone', (
      WidgetTester tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final LoginViewModel viewModel = LoginViewModel(
        authService: FakeAuthService(),
      );
      await tester.pumpWidget(_app(viewModel, language: 'km'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('ចូលប្រើ'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
      expect(
        tester.getRect(find.byType(ElevatedButton)).bottom,
        lessThanOrEqualTo(size.height),
      );

      viewModel.dispose();
    });
  }
}
