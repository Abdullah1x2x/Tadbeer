import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/data/quran/quran_repository.dart';
import 'package:tadbeer/features/quran/qcf/qcf_ayah_text.dart';
import 'package:tadbeer/features/quran/qcf/qcf_layout.dart';
import 'package:tadbeer/features/search/ayah_match.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final repo = QuranRepository.instance;
  setUpAll(() async {
    await repo.init();
    await QcfLayout.instance.init();
  });
  test('matches repeated words in both scripts without changing text', () {
    final ayah = repo.getAyah(1, 5)!;
    final match = AyahMatch.find(ayah, 'إياك')!;
    for (final text in [ayah.text, QcfGlyphs.of(ayah)!.text]) {
      final span = match.span(text);
      expect(span.toPlainText(), text);
      expect(
        span.children!.where((s) => s.style?.backgroundColor != null),
        hasLength(2),
      );
    }
    expect(AyahMatch.find(ayah, '1:5'), isNull);
  });
  testWidgets('reader match expires, restarts and clears on touch', (
    tester,
  ) async {
    final ayah = repo.getAyah(1, 1)!;
    Widget reader() => Directionality(
      textDirection: TextDirection.rtl,
      child: SearchFlash(
        match: AyahMatch.find(ayah, 'الرحمن'),
        child: Builder(
          builder: (context) => Center(
            child: Text(SearchFlash.of(context, ayah) == null ? 'off' : 'on'),
          ),
        ),
      ),
    );
    await tester.pumpWidget(reader());
    expect(find.text('on'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('off'), findsOneWidget);
    await tester.pumpWidget(reader());
    await tester.tap(find.text('on'));
    await tester.pump();
    expect(find.text('off'), findsOneWidget);
  });
}
