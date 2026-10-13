import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/auth/presentation/pages/login_page.dart';
import 'package:allflow/features/auth/presentation/pages/register_page.dart';
import 'package:allflow/features/auth/presentation/widgets/login_form.dart';
import 'package:allflow/features/auth/presentation/widgets/register_form.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_text_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

late SharedPreferences _prefs;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  testWidgets('login page does not expose join space entry', (tester) async {
    await tester.pumpWidget(_buildTestApp(const LoginPage()));
    await tester.pumpAndSettle();

    expect(find.text('加入空间'), findsNothing);
    expect(find.text('或'), findsNothing);
  });

  testWidgets('forgot password is a text action, not a filled button',
      (tester) async {
    await tester.pumpWidget(_buildTestApp(const LoginPage()));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppTextAction, '忘记密码？'), findsOneWidget);
    expect(find.widgetWithText(AppButton, '忘记密码？'), findsNothing);

    final forgotTextRect = tester.getRect(find.text('忘记密码？'));
    final loginButtonRect =
        tester.getRect(find.widgetWithText(AppButton, '登录'));
    expect(forgotTextRect.right, greaterThan(loginButtonRect.center.dx));
    expect(loginButtonRect.right - forgotTextRect.right, AppSpacing.sm);
  });

  testWidgets('primary auth action uses the auth smooth radius',
      (tester) async {
    await tester.pumpWidget(_buildTestApp(const LoginPage()));
    await tester.pumpAndSettle();

    final loginButton =
        tester.widget<AppButton>(find.widgetWithText(AppButton, '登录'));

    expect(loginButton.radius, AppRadius.authAction);
  });

  testWidgets('login submits a non-empty password shorter than six characters',
      (tester) async {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    addTearDown(emailController.dispose);
    addTearDown(passwordController.dispose);
    var signInCount = 0;

    await tester.pumpWidget(
      _buildTestApp(
        Builder(
          builder: (context) => Scaffold(
            body: SingleChildScrollView(
              child: LoginForm(
                formKey: formKey,
                theme: Theme.of(context),
                l10n: context.l10n,
                emailController: emailController,
                passwordController: passwordController,
                isLoading: false,
                errorText: null,
                onSignIn: () {
                  if (formKey.currentState!.validate()) signInCount++;
                },
                onResetPassword: () {},
                onGoRegister: () {},
              ),
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'a@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'abc');
    await tester.tap(find.widgetWithText(AppButton, '登录'));
    await tester.pumpAndSettle();

    expect(signInCount, 1);
    expect(find.text('密码至少需要 6 位字符。'), findsNothing);
  });

  testWidgets('registration still requires a six-character password',
      (tester) async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    addTearDown(nameController.dispose);
    addTearDown(emailController.dispose);
    addTearDown(passwordController.dispose);
    var registerCount = 0;

    await tester.pumpWidget(
      _buildTestApp(
        Builder(
          builder: (context) => Scaffold(
            body: SingleChildScrollView(
              child: RegisterForm(
                formKey: formKey,
                theme: Theme.of(context),
                l10n: context.l10n,
                nameController: nameController,
                emailController: emailController,
                passwordController: passwordController,
                isLoading: false,
                errorText: null,
                isSuccess: false,
                onRegister: () {
                  if (formKey.currentState!.validate()) registerCount++;
                },
                onGoLogin: () {},
              ),
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Theo');
    await tester.enterText(find.byType(TextFormField).at(1), 'a@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'abc');
    await tester.tap(find.widgetWithText(AppButton, '创建账号'));
    await tester.pumpAndSettle();

    expect(registerCount, 0);
    expect(find.text('密码至少需要 6 位字符。'), findsOneWidget);
  });

  testWidgets('register existing-account link is text action, not button',
      (tester) async {
    await tester.pumpWidget(_buildTestApp(const RegisterPage()));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppTextAction, '已有账号？去登录'), findsOneWidget);
    expect(find.widgetWithText(AppButton, '已有账号？去登录'), findsNothing);
  });
}

Widget _buildTestApp(Widget home) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
    ],
    child: MaterialApp(
      locale: const Locale('zh', 'CN'),
      theme: AppTheme.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
      builder: (context, child) {
        context.l10n;
        return child!;
      },
    ),
  );
}
