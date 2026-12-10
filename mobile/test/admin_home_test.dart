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
import 'package:tunas_mekar_jaya/screens/admin_home_screen.dart';
import 'package:tunas_mekar_jaya/screens/main_shell_screen.dart';
import 'package:tunas_mekar_jaya/services/api_service.dart';
import 'package:tunas_mekar_jaya/widgets/empty_state_view.dart';
import 'package:tunas_mekar_jaya/widgets/guest_prompt_view.dart';

void main() {
  const testViewport = Size(390, 844);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<AuthProvider> buildLoggedInAuth({
    required String role,
    required String nama,
    required String email,
  }) async {
    SharedPreferences.setMockInitialValues({'auth_token': 'token-$role'});
    final api = ApiService(
      client: MockClient((request) async {
        if (request.url.path == '/api/auth/me') {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'OK',
              'data': {
                'user': {
                  'id': 1,
                  'nama': nama,
                  'email': email,
                  'no_hp': null,
                  'role': role,
                  'is_active': 1,
                },
              },
            }),
            200,
          );
        }
        if (request.url.path == '/api/auth/logout') {
          return http.Response(jsonEncode({'success': true, 'message': 'OK', 'data': null}), 200);
        }
        return http.Response('{}', 404);
      }),
    );

    final auth = AuthProvider(apiService: api);
    await auth.restoreSession();
    return auth;
  }

  Widget wrapWithAuth(AuthProvider auth, Widget home) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider.value(value: auth),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        themeMode: ThemeMode.light,
        home: home,
      ),
    );
  }

  testWidgets('AdminHomeScreen untuk Staff hanya merender 4 modul dan menyembunyikan 5 modul Owner', (tester) async {
    await tester.binding.setSurfaceSize(testViewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final staffAuth = await buildLoggedInAuth(
      role: 'staff',
      nama: 'Dimas Pratama',
      email: 'dimas@tunasmekarjaya.id',
    );

    await tester.pumpWidget(wrapWithAuth(staffAuth, const AdminHomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Staff Operasional'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Katalog & Stok'), findsOneWidget);
    expect(find.text('Pesanan Masuk'), findsOneWidget);
    expect(find.text('Ulasan Pembeli'), findsOneWidget);

    // 5 modul eksklusif Owner wajib tidak tampil (RULE-11)
    expect(find.text('Manajemen Pemilik'), findsNothing);
    expect(find.text('Persetujuan Batal & Refund'), findsNothing);
    expect(find.text('Voucher Diskon'), findsNothing);
    expect(find.text('Akun Karyawan'), findsNothing);
    expect(find.text('Pengaturan Toko'), findsNothing);
    expect(find.text('Laporan Penjualan'), findsNothing);
  });

  testWidgets('AdminHomeScreen untuk Owner merender 9 modul dan Logout kembali ke MainShellScreen Guest', (tester) async {
    await tester.binding.setSurfaceSize(testViewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final ownerAuth = await buildLoggedInAuth(
      role: 'owner',
      nama: 'Hendra Wijaya',
      email: 'owner@tunasmekarjaya.id',
    );

    await tester.pumpWidget(wrapWithAuth(ownerAuth, const AdminHomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Pemilik Toko'), findsOneWidget);
    expect(find.text('Manajemen Pemilik'), findsOneWidget);
    expect(find.text('Persetujuan Batal & Refund'), findsOneWidget);
    expect(find.text('Voucher Diskon'), findsOneWidget);
    expect(find.text('Akun Karyawan'), findsOneWidget);
    expect(find.text('Pengaturan Toko'), findsOneWidget);
    expect(find.text('Laporan Penjualan'), findsOneWidget);

    // Scroll ke Keluar dan tap Logout -> kembali ke MainShellScreen (Guest)
    await tester.ensureVisible(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.byType(MainShellScreen), findsOneWidget);
    expect(ownerAuth.isAuthenticated, isFalse);
  });

  testWidgets('MainShellScreen mode Customer menampilkan EmptyStateView di Favorit/Pesanan dan profil di Akun', (tester) async {
    await tester.binding.setSurfaceSize(testViewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final custAuth = await buildLoggedInAuth(
      role: 'customer',
      nama: 'Sari Kusuma',
      email: 'sari@contoh.id',
    );

    await tester.pumpWidget(wrapWithAuth(custAuth, const MainShellScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();
    expect(find.byType(EmptyStateView), findsWidgets);
    expect(find.byType(GuestPromptView), findsNothing);

    await tester.tap(find.text('Akun'));
    await tester.pumpAndSettle();
    expect(find.text('Sari Kusuma'), findsOneWidget);
    expect(find.text('Ubah Kata Sandi'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
  });

  testWidgets('Golden: Mode Admin Staff (09 — 4 Modul)', (tester) async {
    await tester.binding.setSurfaceSize(testViewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final staffAuth = await buildLoggedInAuth(
      role: 'staff',
      nama: 'Dimas Pratama',
      email: 'dimas@tunasmekarjaya.id',
    );

    await tester.pumpWidget(wrapWithAuth(staffAuth, const AdminHomeScreen()));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/admin_staff_screen.png'),
    );
  });

  testWidgets('Golden: Mode Admin Owner (10 — 9 Modul)', (tester) async {
    await tester.binding.setSurfaceSize(testViewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final ownerAuth = await buildLoggedInAuth(
      role: 'owner',
      nama: 'Hendra Wijaya',
      email: 'owner@tunasmekarjaya.id',
    );

    await tester.pumpWidget(wrapWithAuth(ownerAuth, const AdminHomeScreen()));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/admin_owner_screen.png'),
    );
  });
}
