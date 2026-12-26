import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/core/theme/theme.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/data/quran/quran_repository.dart';
import 'package:tadbeer/features/quran/qcf/qcf_ayah_text.dart';
import 'package:tadbeer/features/quran/qcf/qcf_layout.dart';
import 'package:tadbeer/features/quran/qcf/qcf_page_body.dart';
import 'package:tadbeer/features/quran/widgets/ayah_action_sheet.dart';
import 'package:tadbeer/data/models/user_settings_model.dart';

void main() {
  late Directory tempDir;

  // Loaded in real time: font loading does not finish under fake time.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await QcfLayout.instance.init();
    await loadDigitalKhatt();
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tadbeer_ayah_sheet_');
    await UserDataStore.instance.init(File('${tempDir.path}/data.json'));
    await QuranRepository.instance.init();
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  Future<void> pumpSheet(WidgetTester tester, int surah, int ayah) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: AyahActionSheet(
            ayah: QuranRepository.instance.getAyah(surah, ayah)!,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  /// Font families the ayah box draws with.
  Set<String> familiesInBox(WidgetTester tester) {
    final rich = tester.widget<RichText>(
      find.descendant(
        of: find.byType(QcfAyahText),
        matching: find.byType(RichText),
      ),
    );
    final families = <String>{};
    rich.text.visitChildren((span) {
      if (span.style?.fontFamily case final family?) families.add(family);
      return true;
    });
    return families;
  }

  testWidgets('the ayah is shown in the Madinah script', (tester) async {
    await pumpSheet(tester, 3, 7);
    expect(familiesInBox(tester), {QcfPageBody.digitalKhattFamily});
    expect(tester.takeException(), isNull);
  });

  testWidgets('the flowing text view keeps the reader\'s font', (tester) async {
    await tester.runAsync(
      () async {
        await UserDataStore.instance.setMushafStyle(MushafStyle.text);
        await UserDataStore.instance.setQuranFontFamily(
          QuranFontFamilyOption.scheherazade,
        );
      },
    );
    await pumpSheet(tester, 3, 7);
    expect(find.byType(QcfAyahText), findsNothing);
    expect(find.textContaining('﴿'), findsOneWidget);
  });
}

/// The bundled Digital Khatt font; tests start with only a stand-in font.
Future<void> loadDigitalKhatt() => (FontLoader(QcfPageBody.digitalKhattFamily)
      ..addFont(rootBundle.load('assets/fonts/DigitalKhattV2.otf')))
    .load();
