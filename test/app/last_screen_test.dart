import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/app/main_shell.dart';
import 'package:tadbeer/core/design_system/design_system.dart';
import 'package:tadbeer/core/theme/theme.dart';
import 'package:tadbeer/data/quran/quran_repository.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/features/daily/ayah_of_day_card.dart';
import 'package:tadbeer/features/quran/screens/quran_screen.dart';
import 'package:tadbeer/features/notes/notes_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final store = UserDataStore.instance;
  late Directory dir;
  Future<void> load() =>
      store.init(File('${dir.path}/user.json'), '${dir.path}/reader.db');

  setUpAll(() async {
    AyahOfTheDay.now = () => DateTime(2026, 11, 12);
    await QuranRepository.instance.init();
  });
  tearDownAll(() => AyahOfTheDay.now = DateTime.now);
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('last_screen_');
    await load();
  });
  tearDown(() => dir.delete(recursive: true));

  Future<void> launch(WidgetTester tester, {ShellTab? initial}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: MainShell(initialTab: initial),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> restart(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(load);
    await launch(tester);
  }

  ShellTab selected(WidgetTester tester) =>
      ShellTab.values[tester
          .widget<FloatingNavBar>(find.byType(FloatingNavBar))
          .selectedIndex];

  for (final tab in ShellTab.values.where((t) => t != ShellTab.home)) {
    testWidgets('restores ${tab.name} from disk and remembers returning home', (
      tester,
    ) async {
      await launch(tester);
      expect(selected(tester), ShellTab.home);
      await tester.runAsync(() async {
        MainShell.selectTab(tester.element(find.byType(FloatingNavBar)), tab);
      });
      await tester.pumpAndSettle();
      await restart(tester);
      expect(selected(tester), tab);
      if (tab == ShellTab.quran) {
        expect(find.byType(QuranScreen), findsOneWidget);
      }
      await tester.runAsync(() async {
        await tester.binding.handlePopRoute();
      });
      await tester.pumpAndSettle();
      await restart(tester);
      expect(selected(tester), ShellTab.home);
    });
  }

  testWidgets('closing Notes from More restores only More', (tester) async {
    await launch(tester);
    await tester.runAsync(() => tester.tap(find.byTooltip('المزيد')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الملاحظات'));
    await tester.pumpAndSettle();
    expect(find.byType(NotesScreen), findsOneWidget);
    await restart(tester);
    expect(selected(tester), ShellTab.more);
    expect(find.byType(NotesScreen), findsNothing);
  });

  testWidgets('unknown destination falls back to Home', (tester) async {
    await tester.runAsync(
      () => store.saveFeatureState('last_screen', {'tab': 'old'}),
    );
    await launch(tester);
    expect(selected(tester), ShellTab.home);
  });

  testWidgets('an explicit launch overrides the saved tab', (tester) async {
    await tester.runAsync(
      () => store.saveFeatureState('last_screen', {'tab': 'more'}),
    );
    await launch(tester, initial: ShellTab.duas);
    expect(selected(tester), ShellTab.duas);
  });
}
