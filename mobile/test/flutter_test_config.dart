import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Memuat font statis `.ttf` (`PlusJakartaSans`) dan `MaterialIcons` sebelum
/// seluruh Widget & Golden Tests berjalan agar teks maupun ikon tidak jatuh
/// ke kotak fallback.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  await _loadPlusJakartaSans();
  await _loadMaterialIcons();
  await testMain();
}

Future<void> _loadPlusJakartaSans() async {
  final loader = FontLoader('PlusJakartaSans');
  const fontFiles = [
    'assets/fonts/PlusJakartaSans-Regular.ttf',
    'assets/fonts/PlusJakartaSans-Medium.ttf',
    'assets/fonts/PlusJakartaSans-SemiBold.ttf',
    'assets/fonts/PlusJakartaSans-Bold.ttf',
  ];

  for (final path in fontFiles) {
    final file = File(path);
    if (file.existsSync()) {
      final bytes = await file.readAsBytes();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
  }

  await loader.load();
}

Future<void> _loadMaterialIcons() async {
  final fontFile = _resolveMaterialIconsFile();
  if (fontFile == null) {
    return;
  }

  final loader = FontLoader('MaterialIcons');
  final bytes = await fontFile.readAsBytes();
  loader.addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

File? _resolveMaterialIconsFile() {
  final candidates = <String>[];

  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null && flutterRoot.isNotEmpty) {
    candidates.add(
      '$flutterRoot${Platform.pathSeparator}bin${Platform.pathSeparator}cache${Platform.pathSeparator}artifacts${Platform.pathSeparator}material_fonts${Platform.pathSeparator}materialicons-regular.otf',
    );
  }

  // Fallback portabel: dari .../bin/cache/dart-sdk/bin/dart(.exe) naik ke bin/cache
  final dartBinDir = File(Platform.resolvedExecutable).parent;
  final cacheDir = dartBinDir.parent.parent;
  candidates.add(
    '${cacheDir.path}${Platform.pathSeparator}artifacts${Platform.pathSeparator}material_fonts${Platform.pathSeparator}materialicons-regular.otf',
  );

  for (final path in candidates) {
    final file = File(path);
    if (file.existsSync()) {
      return file;
    }
  }

  return null;
}
