import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tunas_mekar_jaya/core/theme/app_colors.dart';
import 'package:tunas_mekar_jaya/core/theme/app_theme.dart';
import 'package:tunas_mekar_jaya/main.dart';

void main() {
  testWidgets('App menggunakan Light-Only dan merender kerangka Epik 0', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const TunasMekarJayaApp());
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.light);
    expect(materialApp.theme?.scaffoldBackgroundColor, AppColors.canvasPrimary);
    expect(AppTheme.tabular(const TextStyle()).fontFeatures, isNotEmpty);
    expect(find.text('Tunas Mekar Jaya'), findsWidgets);

    await expectLater(
      find.byType(TunasMekarJayaApp),
      matchesGoldenFile('goldens/bootstrap_light_theme.png'),
    );
  });
}
