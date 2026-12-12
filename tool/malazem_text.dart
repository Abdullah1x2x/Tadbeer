// ignore_for_file: avoid_print
//
// Builds the text of the Huda al-Quran malazem from the "من هدي القرآن"
// platform (huda.yemen-edu.net), approved by the owner as the source.
//
// Input: the JSON saved by the browser script that reads each lesson from
// https://huda.yemen-edu.net/api/lessons/<id>/content (one entry per lesson,
// `paragraphs: [{page, html}]`).
//
// Output: assets/books/malazem/m_XX.json.gz (gzip), one chapter per printed page:
//   {"source", "lessonId", "title", "paged", "chapters": [{"title", "content"}]}
//
// Usage: dart run tool/malazem_text.dart ~/Downloads/huda_malazem.json
import 'dart:convert';
import 'dart:io';

/// Our asset file number -> lesson id on the platform.
const Map<String, int> fileToLesson = {
  // معرفة الله
  'm_64': 75, 'm_68': 76, 'm_67': 77, 'm_70': 78, 'm_69': 79,
  'm_65': 80, 'm_66': 81, 'm_63': 82, 'm_89': 83, 'm_76': 84,
  'm_73': 85, 'm_72': 86, 'm_71': 87, 'm_75': 88, 'm_74': 89,
  // آل عمران والمائدة
  'm_45': 67, 'm_47': 68, 'm_46': 69, 'm_48': 70,
  'm_41': 71, 'm_43': 72, 'm_42': 73, 'm_44': 74,
  // مديح القرآن
  'm_57': 120, 'm_55': 121, 'm_58': 122, 'm_59': 123, 'm_56': 124,
  'm_60': 125, 'm_19': 126,
  // دروس رمضان
  'm_07': 133, 'm_17': 134, 'm_14': 135, 'm_23': 136, 'm_20': 137,
  'm_10': 138, 'm_24': 140, 'm_12': 141, 'm_11': 142, 'm_06': 143,
  'm_15': 144, 'm_21': 145, 'm_18': 146, 'm_08': 147, 'm_25': 148,
  'm_28': 149, 'm_16': 152, 'm_13': 153, 'm_22': 154, 'm_09': 156,
  'm_05': 157,
  // Lessons we had no PDF for
  'm_92': 139, 'm_93': 150, 'm_94': 151, 'm_95': 155,
  // الأدعية والعبادة
  'm_49': 101, 'm_50': 102, 'm_77': 93, 'm_78': 92, 'm_54': 100,
  'm_85': 113,
  // المحاضرات والمناسبات
  'm_27': 128, 'm_01': 129, 'm_30': 130, 'm_36': 95, 'm_53': 131,
  'm_84': 91, 'm_81': 90, 'm_03': 94, 'm_90': 96, 'm_61': 97,
  'm_37': 108, 'm_38': 109, 'm_39': 132, 'm_91': 98, 'm_04': 110,
  'm_80': 106, 'm_33': 111, 'm_26': 119, 'm_40': 103, 'm_86': 127,
  'm_52': 99, 'm_34': 105, 'm_35': 104, 'm_02': 107, 'm_29': 114,
  'm_79': 115, 'm_51': 116, 'm_31': 117, 'm_83': 118, 'm_32': 112,
};

const _arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

String arabicNumber(int n) =>
    n.toString().split('').map((d) => _arabicDigits[int.parse(d)]).join();

/// One lesson HTML fragment -> its paragraphs as plain text.
List<String> htmlToParagraphs(String html) {
  final blocks = html.split(RegExp(r'</(?:p|h\d)>|<br\s*/?>'));
  final out = <String>[];
  for (final block in blocks) {
    var t = block
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&');
    // Justification kashida inside a word ("الحـجارة"), not the " ـ " dash.
    t = t.replaceAllMapped(RegExp(r'([ء-يً-ْ])ـ+(?=[ء-ي])'), (m) => m[1]!);
    t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isNotEmpty) out.add(t);
  }
  return out;
}

/// Paragraphs grouped by the printed page they start on.
List<Map<String, String>> lessonChapters(List<dynamic> paragraphs) {
  final pages = <int, List<String>>{};
  for (final p in paragraphs) {
    final page = (p['page'] as num?)?.toInt() ?? 1;
    pages
        .putIfAbsent(page, () => [])
        .addAll(htmlToParagraphs(p['html'] as String? ?? ''));
  }
  final keys = pages.keys.toList()..sort();
  // Some lessons carry no page numbers on the platform: split them by size.
  if (keys.length == 1 && pages[keys.single]!.join().length > 8000) {
    final chunks = <List<String>>[[]];
    var size = 0;
    for (final para in pages[keys.single]!) {
      if (size > 3500) {
        chunks.add([]);
        size = 0;
      }
      chunks.last.add(para);
      size += para.length;
    }
    return [
      for (var i = 0; i < chunks.length; i++)
        {
          'title': 'القسم ${arabicNumber(i + 1)}',
          'content': chunks[i].join('\n\n'),
        },
    ];
  }
  return [
    for (final k in keys)
      if (pages[k]!.isNotEmpty)
        {
          'title': 'الصفحة ${arabicNumber(k)}',
          'content': pages[k]!.join('\n\n'),
        },
  ];
}

void main(List<String> args) {
  if (args.length != 1) {
    print('Usage: dart run tool/malazem_text.dart <huda_malazem.json>');
    exit(64);
  }
  final data = jsonDecode(File(args.single).readAsStringSync()) as Map;
  final byId = {
    for (final l in data['lessons'] as List) int.parse('${l['id']}'): l,
  };
  var missing = 0;
  fileToLesson.forEach((file, id) {
    final lesson = byId[id];
    if (lesson == null) {
      print('Missing lesson $id for $file');
      missing++;
      return;
    }
    final chapters = lessonChapters(lesson['paragraphs'] as List);
    final out = {
      'source': 'https://huda.yemen-edu.net/lesson/${lesson['slug']}',
      'lessonId': id,
      'title': lesson['meta']['name'],
      // False when the lesson was split by size, not by printed page.
      'paged': chapters.first['title']!.startsWith('الصفحة'),
      'chapters': chapters,
    };
    File('assets/books/malazem/$file.json.gz')
        .writeAsBytesSync(gzip.encode(utf8.encode(jsonEncode(out))));
  });
  print('Wrote ${fileToLesson.length - missing} lessons, $missing missing.');
  if (missing > 0) exit(1);
}
