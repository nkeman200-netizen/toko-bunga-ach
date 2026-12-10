import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tunas_mekar_jaya/core/theme/app_colors.dart';
import 'package:tunas_mekar_jaya/core/theme/app_theme.dart';
import 'package:tunas_mekar_jaya/main.dart';
import 'package:tunas_mekar_jaya/providers/auth_provider.dart';
import 'package:tunas_mekar_jaya/services/api_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App mengunci Light-Only, memakai token Editorial Botani Halus, dan transisi Splash ke Beranda', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final mockAuth = AuthProvider(
      apiService: ApiService(
        client: MockClient((_) async => http.Response('{}', 401)),
      ),
    );

    await tester.pumpWidget(TunasMekarJayaApp(authProvider: mockAuth));

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.light);
    expect(materialApp.theme?.scaffoldBackgroundColor, AppColors.canvasPrimary);
    expect(AppColors.brandPrimary, const Color(0xFF000000));
    expect(AppColors.brandSecondary, const Color(0xFF067647));
    expect(AppTheme.tabular(const TextStyle()).fontFeatures, isNotEmpty);

    // Fase Splash tampil terlebih dahulu
    expect(find.text('Tunas Mekar Jaya'), findsOneWidget);

    // Setelah 1,5 detik otomatis berpindah ke Beranda tanpa tombol penghambat
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Katalog Pilihan'), findsOneWidget);
  });
}
