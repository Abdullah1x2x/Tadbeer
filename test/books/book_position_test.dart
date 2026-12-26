import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/app/localization.dart';
import 'package:tadbeer/core/theme/theme.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/features/books/data/book_model.dart';
import 'package:tadbeer/features/books/data/book_position.dart';
import 'package:tadbeer/features/books/screens/book_reader_screen.dart';
import 'package:tadbeer/features/continue/last_activity.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tadbeer_book_position_');
    await UserDataStore.instance.init(File('${tempDir.path}/data.json'));
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  BookModel book(String id) => BookModel(
    id: id,
    title: 'كتاب $id',
    category: 'كتب',
    chapters: [
      for (var i = 1; i <= 4; i++)
        BookChapter(title: 'فصل $i', content: 'نص الفصل $i\n' * 120),
    ],
  );

  // The way the books section opens a book: no position given.
  Future<void> open(WidgetTester tester, BookModel book) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      AppLocalizationScope(
        currentLanguage: AppLanguage.arabic,
        strings: AppStrings(AppLanguage.arabic),
        onLanguageChanged: (_) {},
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: BookReaderScreen(key: ValueKey(book.id), book: book),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double offset(WidgetTester tester) => tester
      .widget<SingleChildScrollView>(find.byType(SingleChildScrollView).first)
      .controller!
      .offset;

  Future<void> goToChapter(WidgetTester tester, String title) async {
    await tester.tap(
      find.byTooltip(AppStrings(AppLanguage.arabic).tableOfContents),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, title));
    await tester.pumpAndSettle();
  }

  testWidgets('each book reopens at its own chapter and scroll position', (
    tester,
  ) async {
    final a = book('a'), b = book('b');
    await open(tester, a);
    await goToChapter(tester, 'فصل 3');
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    final left = offset(tester);
    expect(left, greaterThan(300));

    await open(tester, b);
    expect(find.text('فصل 1'), findsOneWidget);
    await goToChapter(tester, 'فصل 2');

    await open(tester, a);
    expect(find.text('فصل 3'), findsOneWidget);
    expect(offset(tester), closeTo(left, 1));

    await open(tester, b);
    expect(find.text('فصل 2'), findsOneWidget);
    expect(offset(tester), 0);
  });

  testWidgets('changing chapter starts the new one from its top', (
    tester,
  ) async {
    final a = book('a');
    await tester.runAsync(
      () => BookPosition.save('a', const BookPosition(1, 0.5)),
    );
    await open(tester, a);
    expect(offset(tester), greaterThan(0));
    await goToChapter(tester, 'فصل 4');
    expect(offset(tester), 0);
    await open(tester, a);
    expect(find.text('فصل 4'), findsOneWidget);
    expect(offset(tester), 0);
  });

  testWidgets('a position saved before this feature survives another book', (
    tester,
  ) async {
    await tester.runAsync(
      () => LastActivityStore.record(
        ActivityKind.book,
        ref: 'a',
        title: 'كتاب a',
        position: 2,
      ),
    );
    await open(tester, book('a'));
    expect(find.text('فصل 3'), findsOneWidget);
    await open(tester, book('b'));
    await open(tester, book('a'));
    expect(find.text('فصل 3'), findsOneWidget);
  });
}
