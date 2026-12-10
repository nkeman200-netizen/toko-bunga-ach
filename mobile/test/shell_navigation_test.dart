import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tunas_mekar_jaya/core/theme/app_theme.dart';
import 'package:tunas_mekar_jaya/providers/auth_provider.dart';
import 'package:tunas_mekar_jaya/providers/navigation_provider.dart';
import 'package:tunas_mekar_jaya/screens/beranda_guest_screen.dart';
import 'package:tunas_mekar_jaya/screens/login_screen.dart';
import 'package:tunas_mekar_jaya/screens/main_shell_screen.dart';
import 'package:tunas_mekar_jaya/screens/splash_screen.dart';
import 'package:tunas_mekar_jaya/widgets/guest_prompt_view.dart';

void main() {
  const testViewport = Size(390, 844);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrapWithApp(Widget child) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        themeMode: ThemeMode.light,
        home: child,
      ),
    );
  }

  testWidgets('SplashScreen aman dibuang sebelum 1,5 detik tanpa Timer still pending', (tester) async {
    await tester.pumpWidget(wrapWithApp(const SplashScreen()));
    expect(find.text('Tunas Mekar Jaya'), findsOneWidget);

    // Hapus pohon widget sebelum 1,5 detik selesai -> tidak boleh melempar error Timer pending
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('MainShellScreen berpindah 4 tab dan membuka GuestPrompt pada Keranjang & Notifikasi', (tester) async {
    await tester.binding.setSurfaceSize(testViewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(wrapWithApp(const MainShellScreen()));
    await tester.pumpAndSettle();

    // Tab 0: Beranda
    expect(find.text('Katalog Pilihan'), findsOneWidget);
    expect(find.text('Monstera Deliciosa'), findsOneWidget);
    expect(find.text('Pot Terakota Polos'), findsOneWidget);

    // Tab 1: Favorit
    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Simpan Tanaman Favoritmu'), findsOneWidget);

    // Tab 2: Pesanan
    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Pantau Pesananmu di Sini'), findsOneWidget);

    // Tab 3: Akun
    await tester.tap(find.text('Akun'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke Tunas Mekar Jaya'), findsOneWidget);

    // Tombol Masuk mengarahkan ke LoginScreen
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk').last);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Ikon Keranjang di App Bar membuka layar Guest Prompt Keranjang
    await tester.tap(find.byTooltip('Keranjang'));
    await tester.pumpAndSettle();
    expect(find.text('Keranjang Belanja'), findsOneWidget);

    // Kembali ke MainShell lalu uji ikon Notifikasi
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Kotak Masuk Notifikasi'), findsOneWidget);
  });

  testWidgets('BerandaGuestScreen menampilkan banner offline dan tombol Coba Lagi', (tester) async {
    var retried = false;

    await tester.pumpWidget(
      wrapWithApp(
        Scaffold(
          body: BerandaGuestScreen(
            isOffline: true,
            onRetry: () => retried = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada koneksi internet'), findsOneWidget);
    await tester.tap(find.text('Coba Lagi'));
    await tester.pump();
    expect(retried, isTrue);
  });

  testWidgets('Golden: Splash Screen (01 — Splash)', (tester) async {
    await tester.binding.setSurfaceSize(testViewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      wrapWithApp(const SplashScreen(autoNavigate: false)),
    );

    // Pastikan aset gambar logo terdekode penuh sebelum memotret Golden
    await tester.runAsync(() async {
      final context = tester.element(find.byType(SplashScreen));
      await precacheImage(
        const AssetImage('assets/images/logo_tunas_mekar_jaya.png'),
        context,
      );
    });
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/splash_screen.png'),
    );
  });

  testWidgets('Golden: Beranda Guest (07a — MainShellScreen)', (tester) async {
    await tester.binding.setSurfaceSize(testViewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(wrapWithApp(const MainShellScreen()));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/beranda_guest.png'),
    );
  });

  testWidgets('Golden: Guest Prompt (07c–07g — GuestPromptView)', (tester) async {
    await tester.binding.setSurfaceSize(testViewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      wrapWithApp(
        Scaffold(
          appBar: AppBar(title: const Text('Keranjang')),
          body: GuestPromptView(
            icon: Icons.shopping_cart_outlined,
            title: 'Keranjang Belanja',
            subtitle: 'Masuk untuk menambahkan tanaman ke keranjang dan mulai checkout.',
            onLoginTap: () {},
            onRegisterTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/guest_prompt.png'),
    );
  });
}
