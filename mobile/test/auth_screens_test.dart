import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tunas_mekar_jaya/core/theme/app_theme.dart';
import 'package:tunas_mekar_jaya/providers/auth_provider.dart';
import 'package:tunas_mekar_jaya/providers/navigation_provider.dart';
import 'package:tunas_mekar_jaya/screens/change_password_screen.dart';
import 'package:tunas_mekar_jaya/screens/forgot_password_screen.dart';
import 'package:tunas_mekar_jaya/screens/login_screen.dart';
import 'package:tunas_mekar_jaya/screens/register_screen.dart';
import 'package:tunas_mekar_jaya/screens/reset_password_screen.dart';
import 'package:tunas_mekar_jaya/services/api_service.dart';

void main() {
  const testViewport = Size(390, 844);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrapAuthApp(Widget home, {MockClient? client, AuthProvider? authProvider}) {
    final api = ApiService(
      client: client ?? MockClient((_) async => http.Response('{"success":true,"data":null}', 200)),
    );
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        if (authProvider != null)
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider)
        else
          ChangeNotifierProvider(create: (_) => AuthProvider(apiService: api)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        themeMode: ThemeMode.light,
        home: home,
      ),
    );
  }

  testWidgets('LoginScreen menampilkan error 422 per-field & berpindah ke ForgotPassword', (tester) async {
    await tester.binding.setSurfaceSize(testViewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final client = MockClient((request) async {
      if (request.url.path == '/api/auth/login') {
        return http.Response(
          jsonEncode({
            'success': false,
            'message': 'Email atau kata sandi tidak sesuai.',
            'errors': {'password': 'Kata sandi wajib diisi.'},
          }),
          422,
        );
      }
      return http.Response('{}', 404);
    });

    await tester.pumpWidget(wrapAuthApp(const LoginScreen(), client: client));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'sari@contoh.id');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau kata sandi tidak sesuai.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);

    await tester.tap(find.text('Lupa Kata Sandi?'));
    await tester.pumpAndSettle();
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
  });

  testWidgets('ResetPasswordScreen menjalankan timer cooldown 60 detik dan aman saat dispose', (tester) async {
    await tester.binding.setSurfaceSize(testViewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      wrapAuthApp(const ResetPasswordScreen(initialEmail: 'sari@contoh.id')),
    );
    await tester.pump();

    expect(find.textContaining('Kirim ulang dalam 00:'), findsOneWidget);

    await tester.pump(const Duration(seconds: 60));
    await tester.pump();
    expect(find.text('Kirim Ulang Kode'), findsOneWidget);

    // Pastikan dispose tidak meninggalkan Timer pending
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('ChangePasswordScreen memanggil /api/auth/change-password dan kembali', (tester) async {
    await tester.binding.setSurfaceSize(testViewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    var changed = false;
    final client = MockClient((request) async {
      if (request.url.path == '/api/auth/login') {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Berhasil masuk.',
            'data': {
              'token': 'token-aktif-123',
              'user': {
                'id': 3,
                'nama': 'Sari Kusuma',
                'email': 'sari@contoh.id',
                'role': 'customer',
                'is_active': true,
              },
            },
          }),
          200,
        );
      }
      if (request.url.path == '/api/auth/change-password') {
        changed = true;
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Kata sandi diperbarui. Sesi di perangkat lain telah dikeluarkan.',
            'data': null,
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final auth = AuthProvider(apiService: ApiService(client: client));
    await auth.login(email: 'sari@contoh.id', password: 'password123');

    await tester.pumpWidget(wrapAuthApp(const ChangePasswordScreen(), authProvider: auth));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'password123');
    await tester.enterText(find.byType(TextFormField).at(1), 'sandibaru123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan Kata Sandi'));
    await tester.pumpAndSettle();

    expect(changed, isTrue);
  });

  testWidgets('Golden: Login Screen (02a)', (tester) async {
    await tester.binding.setSurfaceSize(testViewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(wrapAuthApp(const LoginScreen()));
    await tester.runAsync(() async {
      final context = tester.element(find.byType(LoginScreen));
      await precacheImage(
        const AssetImage('assets/images/logo_tunas_mekar_jaya.png'),
        context,
      );
    });
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/login_screen.png'),
    );
  });

  testWidgets('Golden: Register Screen (03a)', (tester) async {
    await tester.binding.setSurfaceSize(testViewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(wrapAuthApp(const RegisterScreen()));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/register_screen.png'),
    );
  });
}
