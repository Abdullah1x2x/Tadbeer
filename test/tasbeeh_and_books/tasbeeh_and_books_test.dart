import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadbeer/core/design_system/design_system.dart';
import 'package:tadbeer/app/app.dart';
import 'package:tadbeer/app/localization.dart';
import 'package:tadbeer/data/storage/user_data_store.dart';
import 'package:tadbeer/features/books/screens/book_reader_screen.dart';
import 'package:tadbeer/features/books/data/book_repository.dart';
import 'package:tadbeer/features/books/screens/books_screen.dart';
import 'package:tadbeer/features/books/data/curated_books.dart';
import 'package:tadbeer/features/home/home_screen.dart';
import 'package:tadbeer/data/quran/quran_repository.dart';
import 'package:tadbeer/features/tasbeeh/tasbeeh_model.dart';
import 'package:tadbeer/features/tasbeeh/tasbeeh_screen.dart';

Widget buildTestWidget(Widget child) {
  return MaterialApp(
    home: AppLocalizationScope(
      currentLanguage: AppLanguage.arabic,
      strings: AppStrings(AppLanguage.arabic),
      onLanguageChanged: (_) {},
      child: Directionality(textDirection: TextDirection.rtl, child: child),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await QuranRepository.instance.init();
  });

  group('Tasbeeh & Istighfar Tests', () {
    late TasbeehRepository repo;

    setUp(() async {
      repo = TasbeehRepository.instance;
      await repo.init();
      repo.resetCurrentCount();
      repo.setActiveDhikr(TasbeehDhikr.defaultDhikrs.first);
    });

    test('TasbeehRepository increments and triggers target completion', () {
      repo.setTarget(3);
      expect(repo.currentCount, 0);

      expect(repo.increment(), isFalse);
      expect(repo.currentCount, 1);

      expect(repo.increment(), isFalse);
      expect(repo.currentCount, 2);

      expect(repo.increment(), isTrue);
      expect(repo.currentCount, 3);
    });

    test('TasbeehRepository resets current count while retaining lifetime', () {
      final initialLifetime = repo.lifetimeTotalCount;
      repo.increment();
      repo.increment();
      expect(repo.currentCount, 2);
      expect(repo.lifetimeTotalCount, initialLifetime + 2);

      repo.resetCurrentCount();
      expect(repo.currentCount, 0);
      expect(repo.lifetimeTotalCount, initialLifetime + 2);
    });

    test(
      'TasbeehDhikr catalog has 49 authentic items across both sections',
      () {
        expect(TasbeehDhikr.defaultDhikrs.length, 49);
        expect(TasbeehDhikr.istighfarDhikrs.length, 20);
        expect(TasbeehDhikr.tasbeehDhikrs.length, 29);
        expect(TasbeehDhikr.categories, containsAll(['استغفار', 'تسبيح']));

        for (final cat in ['استغفار', 'تسبيح']) {
          final count = TasbeehDhikr.defaultDhikrs
              .where((d) => d.category == cat)
              .length;
          expect(
            count,
            greaterThan(0),
            reason: 'Category $cat should have items',
          );
        }
      },
    );

    test('TasbeehRepository nextDhikr and previousDhikr cycles correctly', () {
      final total = TasbeehDhikr.defaultDhikrs.length;
      expect(repo.activeDhikr.id, TasbeehDhikr.defaultDhikrs.first.id);

      repo.nextDhikr();
      expect(repo.activeDhikr.id, TasbeehDhikr.defaultDhikrs[1].id);

      repo.previousDhikr();
      expect(repo.activeDhikr.id, TasbeehDhikr.defaultDhikrs.first.id);

      repo.previousDhikr();
      expect(repo.activeDhikr.id, TasbeehDhikr.defaultDhikrs[total - 1].id);

      // Testing within scoped pool
      final pool = TasbeehDhikr.defaultDhikrs
          .where((d) => d.category == 'تسبيح')
          .toList();
      repo.setActiveDhikr(pool.first);
      expect(repo.activeDhikr.id, pool[0].id);

      repo.nextDhikr(pool: pool);
      expect(repo.activeDhikr.id, pool[1].id);
    });

    test('TasbeehRepository auto-advance toggling works', () {
      repo.setAutoAdvance(true);
      expect(repo.autoAdvanceEnabled, isTrue);

      repo.toggleAutoAdvance();
      expect(repo.autoAdvanceEnabled, isFalse);

      repo.toggleAutoAdvance();
      expect(repo.autoAdvanceEnabled, isTrue);
    });

    testWidgets('TasbeehScreen renders and responds to tap counting', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(const TasbeehScreen()));
      await tester.pumpAndSettle();

      expect(find.text('استغفار وتسبيح'), findsOneWidget);
      expect(
        find.text(TasbeehDhikr.defaultDhikrs.first.arabicText),
        findsOneWidget,
      );

      final initialCount = repo.currentCount;
      // Tap on the center counting circle area
      await tester.tap(find.text('انقر في أي مكان للعدّ'));
      await tester.pumpAndSettle();

      expect(repo.currentCount, initialCount + 1);
    });

    testWidgets('TasbeehScreen auto-advances when target reached', (
      WidgetTester tester,
    ) async {
      repo.setActiveDhikr(TasbeehDhikr.defaultDhikrs.first);
      repo.setAutoAdvance(true);
      repo.setTarget(1);
      repo.resetCurrentCount();

      await tester.pumpWidget(buildTestWidget(const TasbeehScreen()));
      await tester.pumpAndSettle();

      expect(repo.currentCount, 0);
      final firstDhikrId = repo.activeDhikr.id;

      // Tap once to reach target (1 of 1)
      await tester.tap(find.text('انقر في أي مكان للعدّ'));
      await tester.pumpAndSettle();

      // Should automatically advance to the next dhikr and reset count to 0
      expect(repo.activeDhikr.id, isNot(firstDhikrId));
      expect(repo.currentCount, 0);
      expect(find.textContaining('تم الانتقال تلقائياً'), findsOneWidget);
    });

    testWidgets('TasbeehScreen switches dhikr via Next and Previous buttons', (
      WidgetTester tester,
    ) async {
      repo.setActiveDhikr(TasbeehDhikr.defaultDhikrs.first);
      await tester.pumpWidget(buildTestWidget(const TasbeehScreen()));
      await tester.pumpAndSettle();

      final firstId = repo.activeDhikr.id;

      // Tap Next button (tooltip: 'الذكر التالي')
      await tester.tap(find.byTooltip('الذكر التالي'));
      await tester.pumpAndSettle();

      expect(repo.activeDhikr.id, isNot(firstId));

      // Tap Previous button (tooltip: 'الذكر السابق')
      await tester.tap(find.byTooltip('الذكر السابق'));
      await tester.pumpAndSettle();

      expect(repo.activeDhikr.id, firstId);
    });

    testWidgets(
      'TasbeehScreen switches sections between Istighfar and Tasbeeh',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestWidget(const TasbeehScreen()));
        await tester.pumpAndSettle();

        expect(repo.activeDhikr.isIstighfar, isTrue);

        // 1. Switch to Tasbeeh section
        final tasbeehTab = find.textContaining('التسبيح');
        expect(tasbeehTab, findsWidgets);
        await tester.tap(tasbeehTab.first);
        await tester.pumpAndSettle();

        expect(repo.activeDhikr.isTasbeeh, isTrue);
        expect(repo.activeSection, DhikrSection.tasbeeh);

        // 2. Switch back to Istighfar section
        final istighfarTab = find.textContaining('الاستغفار');
        expect(istighfarTab, findsWidgets);
        await tester.tap(istighfarTab.first);
        await tester.pumpAndSettle();

        expect(repo.activeDhikr.isIstighfar, isTrue);
        expect(repo.activeSection, DhikrSection.istighfar);
      },
    );

    test('TasbeehRepository setActiveSection switches active dhikr between sections', () {
      repo.setActiveSection(DhikrSection.istighfar);
      expect(repo.activeSection, DhikrSection.istighfar);
      expect(repo.activeDhikr.isIstighfar, isTrue);

      repo.setActiveSection(DhikrSection.tasbeeh);
      expect(repo.activeSection, DhikrSection.tasbeeh);
      expect(repo.activeDhikr.isTasbeeh, isTrue);
      expect(repo.activeDhikr.id, TasbeehDhikr.tasbeehDhikrs.first.id);

      repo.setActiveSection(DhikrSection.istighfar);
      expect(repo.activeSection, DhikrSection.istighfar);
      expect(repo.activeDhikr.id, TasbeehDhikr.istighfarDhikrs.first.id);
    });

    testWidgets('TasbeehScreen changes target count via control chips', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(const TasbeehScreen()));
      await tester.pumpAndSettle();

      // Target chips live in the "count settings" sheet.
      await tester.tap(find.byTooltip('ضبط العدّ'));
      await tester.pumpAndSettle();

      // Tap 33 target
      final target33 = find.text('٣٣ مرة');
      expect(target33, findsOneWidget);
      await tester.ensureVisible(target33);
      await tester.tap(target33);
      await tester.pumpAndSettle();
      expect(repo.targetCount, 33);

      // Tap Free Count (0)
      final freeCount = find.text('عدّ حر (مفتوح)');
      expect(freeCount, findsOneWidget);
      await tester.ensureVisible(freeCount);
      await tester.tap(freeCount);
      await tester.pumpAndSettle();
      expect(repo.targetCount, 0);

      // Tap 100 target
      final target100 = find.text('١٠٠ مرة');
      expect(target100, findsOneWidget);
      await tester.ensureVisible(target100);
      await tester.tap(target100);
      await tester.pumpAndSettle();
      expect(repo.targetCount, 100);
    });

    testWidgets('TasbeehScreen copies dhikr text to clipboard', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(const TasbeehScreen()));
      await tester.pumpAndSettle();

      final copyButton = find.byTooltip('نسخ نص الذكر');
      expect(copyButton, findsOneWidget);
      await tester.tap(copyButton);
      await tester.pumpAndSettle();

      expect(find.textContaining('تم نسخ نص الذكر'), findsOneWidget);
    });

    testWidgets(
      'TasbeehScreen AppBar has BackButton on right, actions on left, and dhikr text centered',
      (WidgetTester tester) async {
        // The back arrow appears when the screen is pushed (not as a tab).
        await tester.pumpWidget(buildTestWidget(const SizedBox()));
        tester
            .state<NavigatorState>(find.byType(Navigator))
            .push(MaterialPageRoute(builder: (_) => const TasbeehScreen()));
        await tester.pumpAndSettle();

        final backButtonFinder = find.byType(BackButton);
        expect(backButtonFinder, findsOneWidget);

        final resetButtonFinder = find.byTooltip('تصفير عداد الدورة');
        expect(resetButtonFinder, findsOneWidget);

        final backOffset = tester.getCenter(backButtonFinder);
        final resetOffset = tester.getCenter(resetButtonFinder);

        // In RTL: BackButton (leading) is on the right, actions on the left
        expect(backOffset.dx, greaterThan(resetOffset.dx));
        expect(backOffset.dx, greaterThan(400.0));
        expect(resetOffset.dx, lessThan(400.0));

        // Dhikr text is strictly centered
        final dhikrTextFinder = find.text(repo.activeDhikr.arabicText);
        expect(dhikrTextFinder, findsOneWidget);
        final textWidget = tester.widget<Text>(dhikrTextFinder);
        expect(textWidget.textAlign, TextAlign.center);

        final textCenter = tester.getCenter(dhikrTextFinder);
        expect((textCenter.dx - 400.0).abs(), lessThan(10.0));
      },
    );

    test(
      'TasbeehDhikr estimated pace calculates smartly and respects override',
      () {
        const shortDhikr = TasbeehDhikr(
          id: 'short',
          arabicText: 'سبحان الله',
          englishTranslation: 'Glory be to Allah',
          virtue: 'تسبيح',
          category: 'تسبيح',
        );
        // 2 words -> 800 + 640 = 1440ms -> 1.4s
        expect(shortDhikr.estimatedPaceSeconds, 1.4);
        expect(
          shortDhikr.estimatedPaceDuration,
          const Duration(milliseconds: 1400),
        );

        const overriddenDhikr = TasbeehDhikr(
          id: 'custom',
          arabicText: 'سبحان الله',
          englishTranslation: 'Glory be to Allah',
          virtue: 'تسبيح',
          category: 'تسبيح',
          paceSeconds: 2.5,
        );
        expect(overriddenDhikr.estimatedPaceSeconds, 2.5);

        const longDhikr = TasbeehDhikr(
          id: 'long',
          arabicText: 'اللهم أنت ربي لا إله إلا أنت خلقتني وأنا عبدك وأنا على عهدك ووعدك ما استطعت',
          englishTranslation: 'O Allah, You are my Lord...',
          virtue: 'استغفار',
          category: 'استغفار',
        );
        expect(longDhikr.estimatedPaceSeconds, greaterThan(4.0));
        expect(longDhikr.estimatedPaceSeconds, lessThanOrEqualTo(7.0));
      },
    );

    testWidgets(
      'TasbeehScreen auto-counter toggles, adjusts pace, and counts automatically',
      (WidgetTester tester) async {
        repo.resetCurrentCount();
        repo.setTarget(10);
        repo.setActiveDhikr(TasbeehDhikr.defaultDhikrs.first);

        await tester.pumpWidget(buildTestWidget(const TasbeehScreen()));
        await tester.pumpAndSettle();

        // Verify auto-count button is present with 'عدّ تلقائي'
        final autoCountButton = find.text('عدّ تلقائي');
        expect(autoCountButton, findsOneWidget);
        expect(find.textContaining('إيقاع'), findsOneWidget);

        final initialPaceFinder = find.textContaining('إيقاع');
        final initialPaceText = tester.widget<Text>(initialPaceFinder).data!;

        // Tap speed up (-)
        await tester.tap(find.byTooltip('تسريع الوتيرة'));
        await tester.pump();
        final fasterPaceText = tester
            .widget<Text>(find.textContaining('إيقاع'))
            .data!;
        expect(fasterPaceText, isNot(equals(initialPaceText)));

        // Tap slow down (+)
        await tester.tap(find.byTooltip('إبطاء الوتيرة'));
        await tester.pump();
        expect(
          tester.widget<Text>(find.textContaining('إيقاع')).data!,
          initialPaceText,
        );

        // Start auto-counting
        await tester.tap(autoCountButton);
        await tester.pump();
        expect(find.text('إيقاف'), findsOneWidget);

        // Fast-forward time to simulate auto-count timer ticks
        expect(repo.currentCount, 0);
        await tester.pump(const Duration(seconds: 4));
        expect(repo.currentCount, greaterThan(0));

        // Stop auto-counting
        await tester.tap(find.text('إيقاف'));
        await tester.pump();
        expect(find.text('عدّ تلقائي'), findsOneWidget);
      },
    );

    testWidgets('TasbeehScreen does NOT render virtue text in the card', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(const TasbeehScreen()));
      await tester.pumpAndSettle();

      final activeVirtue = repo.activeDhikr.virtue;
      expect(activeVirtue.isNotEmpty, isTrue);
      expect(find.text(activeVirtue), findsNothing);
    });
  });

  group('Books & Booklets Tests', () {
    setUp(() async {
      await BookRepository.instance.init(reload: true);
      BookRepository.instance.replaceForTest();
    });

    test('BookModel defaultBooks is empty as requested', () {
      expect(BookModel.defaultBooks.isEmpty, isTrue);
    });

    testWidgets('BooksScreen displays empty state when no books exist', (
      WidgetTester tester,
    ) async {
      BookRepository.instance.replaceForTest();
      await tester.pumpWidget(buildTestWidget(const BooksScreen()));
      await tester.pumpAndSettle();

      expect(find.text('كتب وملازم'), findsOneWidget);
      expect(find.text('قسم الكتب والملازم فارغ حالياً'), findsOneWidget);
    });

    testWidgets('BooksScreen displays added sections and navigates to books', (
      WidgetTester tester,
    ) async {
      BookRepository.instance.replaceForTest(
        sections: const [
          BookSection(id: 's1', name: 'ملازم التدبر', description: ''),
        ],
        books: const [
          BookModel(
            id: 'b1',
            title: 'ملزمة مدارسة الكهف',
            category: 'ملازم التدبر',
            chapters: [
              BookChapter(title: 'المقدمة', content: 'قصص سورة الكهف'),
            ],
          ),
        ],
      );

      await tester.pumpWidget(buildTestWidget(const BooksScreen()));
      await tester.pumpAndSettle();

      expect(find.text('كتب وملازم'), findsOneWidget);
      expect(find.text('ملازم التدبر'), findsWidgets);

      // Tap on section to navigate into BookSectionScreen
      await tester.tap(find.text('ملازم التدبر'));
      await tester.pumpAndSettle();

      expect(find.text('ملزمة مدارسة الكهف'), findsOneWidget);
    });

    testWidgets(
      'BookReaderScreen renders chapter content and navigates chapters',
      (WidgetTester tester) async {
        const book = BookModel(
          id: 'test_book_custom',
          title: 'ملزمة القواعد الحسان',
          category: 'ملازم',
          chapters: [
            BookChapter(
              title: 'المبحث الأول: الإخلاص',
              content: 'نص المبحث الأول عن الإخلاص',
            ),
            BookChapter(
              title: 'المبحث الثاني: التدبر',
              content: 'نص المبحث الثاني عن التدبر',
            ),
          ],
        );

        await tester.pumpWidget(
          buildTestWidget(
            const BookReaderScreen(book: book, initialChapterIndex: 0),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('ملزمة القواعد الحسان'), findsOneWidget);
        expect(find.text('المبحث الأول: الإخلاص'), findsOneWidget);
        expect(find.text('نص المبحث الأول عن الإخلاص'), findsOneWidget);

        // Scroll to Next Chapter button and tap it
        await tester.ensureVisible(find.text('المبحث التالي'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('المبحث التالي'));
        await tester.pumpAndSettle();

        expect(find.text('المبحث الثاني: التدبر'), findsOneWidget);
        expect(find.text('نص المبحث الثاني عن التدبر'), findsOneWidget);
      },
    );

    testWidgets('BookReaderScreen renders PDF attachment info card', (
      WidgetTester tester,
    ) async {
      const pdfBook = BookModel(
        id: 'test_pdf_custom',
        title: 'ملخص التفسير الموضوعي',
        category: 'ملازم',
        filePath: '/mock/path/tafseer.pdf',
        fileName: 'tafseer.pdf',
        fileType: 'pdf',
        fileSizeBytes: 2097152,
      );

      await tester.pumpWidget(
        buildTestWidget(const BookReaderScreen(book: pdfBook)),
      );
      await tester.pumpAndSettle();

      expect(find.text('ملخص التفسير الموضوعي'), findsWidgets);
      expect(find.text('فتح ومطالعة ملف PDF'), findsOneWidget);
    });

    testWidgets(
      'BookReaderScreen loads a malazem chapter file at the saved page',
      (WidgetTester tester) async {
        final book = curatedBookSections[2].books
            .firstWhere((b) => b.id == 'malzamah_64')
            .toBookModel('ملازم هدي القرآن الكريم');
        expect(book.isChapterFile, isTrue);
        expect(book.isPdf, isFalse);

        await tester.runAsync(() async {
          await tester.pumpWidget(
            buildTestWidget(
              BookReaderScreen(book: book, initialChapterIndex: 2),
            ),
          );
          // Asset loading and gzip decoding finish outside the fake clock.
          for (
            var i = 0;
            i < 50 && find.text('الصفحة ٣').evaluate().isEmpty;
            i++
          ) {
            await Future<void>.delayed(const Duration(milliseconds: 20));
            await tester.pump();
          }
        });

        expect(find.text('الصفحة ٣'), findsOneWidget);
      // Printed pages are named as pages, not as sections.
      expect(find.text('صفحة ٣ من ١٦'), findsOneWidget);
      expect(find.text('المبحث التالي'), findsNothing);
      await tester.ensureVisible(find.text('الصفحة التالية'));
      expect(find.text('الصفحة السابقة'), findsOneWidget);
        expect(find.byTooltip('مشاركة الملف'), findsNothing);
      },
    );

    test('every malazem asset exists, and chapter files decode', () {
      for (final b in curatedBookSections[2].books) {
        final file = File(b.assetPath!);
        expect(file.existsSync(), isTrue, reason: b.assetPath);
        if (!b.assetPath!.endsWith('.json.gz')) continue;
        final json = jsonDecode(
          utf8.decode(gzip.decode(file.readAsBytesSync())),
        ) as Map<String, dynamic>;
        expect(json['chapters'], isNotEmpty, reason: b.assetPath);
      }
    });

    test('curatedBookSections contains Sayyed Hussein booklets, Ahlulbayt heritage, and Quranic sciences', () {
      expect(curatedBookSections.length, 3);
      expect(
        curatedBookSections[0].name,
        'تراث وأدعية أهل البيت (عليهم السلام)',
      );
      expect(curatedBookSections[1].name, 'علوم وتدبر القرآن الكريم');
      expect(curatedBookSections[2].name, 'ملازم هدي القرآن الكريم');

      final malazemSec = curatedBookSections[2];
      expect(malazemSec.books.length, 91);
      expect(
        malazemSec.books.every(
          (b) => b.author == 'السيد حسين بدر الدين الحوثي',
        ),
        isTrue,
      );
      expect(
        malazemSec.books.every(
          (b) =>
              b.assetPath != null &&
              b.assetPath!.startsWith('assets/books/malazem/'),
        ),
        isTrue,
      );
      // Every booklet is the full text from the approved platform: no PDF,
      // no summary chapters written in code.
      expect(
        malazemSec.books.every(
          (b) => b.assetPath!.endsWith('.json.gz') && b.chapters.isEmpty,
        ),
        isTrue,
      );
      expect(malazemSec.books.any((b) => b.title.contains('الصف')), isFalse);
      expect(
        malazemSec.books.any(
          (b) => b.title.contains('الدرس الثالث والعشرون — سورة المائدة'),
        ),
        isTrue,
      );
      expect(
        malazemSec.books.any(
          (b) => b.title.contains('وعده ووعيده — الدرس التاسع'),
        ),
        isTrue,
      );
      expect(
        malazemSec.books.any((b) => b.title.contains('مسؤولية أهل البيت')),
        isTrue,
      );
      expect(
        malazemSec.books.any((b) => b.title.contains('الثقافة القرآنية')),
        isTrue,
      );

      final ahlulbaytSec = curatedBookSections[0];
      expect(ahlulbaytSec.books.length, 4);
      expect(
        ahlulbaytSec.books.any((b) => b.title == 'الصحيفة السجادية الكاملة'),
        isTrue,
      );
      final sahifah = ahlulbaytSec.books.firstWhere(
        (b) => b.title == 'الصحيفة السجادية الكاملة',
      );
      expect(sahifah.chapters.length, 54);
      expect(sahifah.chapters[19].title, 'الدعاء العشرون (مكارم الأخلاق)');
      expect(
        sahifah.chapters.every(
          (c) => !c.title.contains('\u06cc') && !c.content.contains('\u06cc'),
        ),
        isTrue,
      );

      expect(ahlulbaytSec.books.any((b) => b.title == 'رسالة الحقوق'), isTrue);
      final huquq = ahlulbaytSec.books.firstWhere(
        (b) => b.title == 'رسالة الحقوق',
      );
      expect(huquq.chapters.length, 17);

      expect(
        ahlulbaytSec.books.any((b) => b.title.contains('نهج البلاغة')),
        isTrue,
      );
      expect(
        ahlulbaytSec.books.any((b) => b.title.contains('تحف العقول')),
        isTrue,
      );

      final quranSciencesSec = curatedBookSections[1];
      expect(quranSciencesSec.books.length, 3);
      expect(
        quranSciencesSec.books.any(
          (b) => b.title.contains('أخلاق حَمَلَة القرآن'),
        ),
        isTrue,
      );
      expect(
        quranSciencesSec.books.any(
          (b) => b.title.contains('قواعد وأصول في تدبر القرآن'),
        ),
        isTrue,
      );
      expect(
        quranSciencesSec.books.any((b) => b.title.contains('التبيان')),
        isTrue,
      );
    });

    testWidgets(
      'BooksScreen renders sections, navigates into Sayyed Hussein, and filters',
      (WidgetTester tester) async {
        await tester.runAsync(() => BookRepository.instance.init(reload: true));
        await tester.pumpWidget(buildTestWidget(const BooksScreen()));
        await tester.pumpAndSettle();

        expect(find.text('كتب وملازم'), findsWidgets);

        // Section cards exist in the directory
        expect(find.textContaining('ملازم هدي القرآن الكريم'), findsWidgets);
        expect(find.textContaining('تراث وأدعية أهل البيت'), findsWidgets);
        expect(find.textContaining('علوم وتدبر القرآن الكريم'), findsWidgets);

        // Tap on 'ملازم هدي القرآن الكريم' section card to enter the section
        final malazemCard = find.textContaining('ملازم هدي القرآن الكريم');
        await tester.tap(malazemCard.first);
        await tester.pumpAndSettle();

        // Inside BookSectionScreen: verify series filter chips appear
        expect(find.textContaining('معرفة الله'), findsWidgets);
        expect(find.textContaining('مديح القرآن'), findsWidgets);

        // Search for specific booklet title inside the section
        await tester.enterText(find.byType(TextField), 'يوم القدس العالمي');
        await tester.pump();

        expect(find.textContaining('يوم القدس العالمي'), findsWidgets);
      },
    );
  });

  group('HomeScreen Integration Tests', () {
    testWidgets('HomeScreen renders cards and navigates properly', (
      WidgetTester tester,
    ) async {
      await tester.runAsync(() async {
        await UserDataStore.instance.updateSettings(
          UserDataStore.instance.settings.copyWith(
            hideTadbeerIntroPermanently: true,
            themeChosen: true,
          ),
        );
      });

      await tester.pumpWidget(const TadbeerApp());
      await tester.pumpAndSettle();

      // Istighfar lives in its bar tab; books live in More.
      expect(find.text('استغفار وتسبيح'), findsNothing);
      expect(find.text('كتب وملازم'), findsNothing);

      await tester.tap(find.byTooltip('الاستغفار'));
      await tester.pumpAndSettle();
      expect(find.byType(TasbeehScreen), findsOneWidget);
      expect(find.byType(FloatingNavBar), findsOneWidget);

      final counter = find.text('انقر في أي مكان للعدّ');
      for (final direction in [-1, 1]) {
        await tester.fling(counter, Offset(120.0 * direction, 0), 1200);
        await tester.pumpAndSettle();
        expect(find.byType(TasbeehScreen), findsOneWidget);
      }

      final circle = find.ancestor(
        of: counter,
        matching: find.byType(ClipOval),
      );
      final outsideCircle = tester.getTopLeft(circle) + const Offset(3, 3);
      await tester.flingFrom(outsideCircle, const Offset(120, 0), 1200);
      await tester.pumpAndSettle();
      expect(find.byType(TasbeehScreen), findsNothing);

      // Back to Home through the bottom bar
      await tester.tap(find.byTooltip('الرئيسية'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.tap(find.byTooltip('المزيد'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('كتب وملازم'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('كتب وملازم'));
      await tester.pumpAndSettle();

      expect(find.byType(BooksScreen), findsOneWidget);
    });
  });
}
