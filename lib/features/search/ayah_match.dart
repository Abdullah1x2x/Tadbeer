import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../core/utils/arabic_root_search_helper.dart';
import '../../core/utils/arabic_search_normalizer.dart';
import '../../data/quran/quran_models.dart';
import '../../data/quran/quran_repository.dart';

class AyahMatch {
  final int id;
  final Set<String> words;
  AyahMatch._(this.id, this.words);

  static AyahMatch? find(Ayah ayah, String query) {
    final normalize = ArabicSearchNormalizer.normalize;
    final tokens = ayah.text.split(RegExp(r'\s+'));
    final words = <String>{};
    final root = ArabicRootSearchHelper.isRootQuery(query);
    final terms = root
        ? ArabicRootSearchHelper.getRootForms(
            ArabicRootSearchHelper.extractRoot(query),
          )
        : normalize(query).split(' ');
    final loose = ArabicSearchNormalizer.withoutHamza(query).split(' ');
    for (final (i, term) in terms.indexed) {
      if (term.isEmpty) continue;
      final hits = tokens.where((w) => normalize(w).contains(term)).toList();
      if (!root && i < loose.length && loose[i].isNotEmpty) {
        final pattern = QuranRepository.atWordStart(loose[i]);
        hits.addAll(
          tokens.where(
            (w) => pattern.hasMatch(ArabicSearchNormalizer.withoutHamza(w)),
          ),
        );
      }
      if (!root && hits.isEmpty && term.startsWith('ال') && term.length >= 4) {
        hits.addAll(
          tokens.where((w) => normalize(w).contains(term.substring(2))),
        );
      }
      words.addAll(hits.map(normalize));
    }
    return words.isEmpty ? null : AyahMatch._(ayah.id, words);
  }

  // نلوّن الكلمة كاملة حتى لا تنفصل حركاتها أو تتغير حروفها عند المدّ.
  static TextSpan render({
    required AyahMatch? match,
    required String text,
    TextStyle? style,
    GestureRecognizer? recognizer,
    String? semanticsLabel,
  }) =>
      match?.span(
        text,
        style: style,
        recognizer: recognizer,
        semanticsLabel: semanticsLabel,
      ) ??
      TextSpan(
        text: text,
        style: style,
        recognizer: recognizer,
        semanticsLabel: semanticsLabel,
      );
  TextSpan span(
    String text, {
    TextStyle? style,
    GestureRecognizer? recognizer,
    String? semanticsLabel,
  }) {
    TextSpan part(String value, bool hit) => TextSpan(
      text: value,
      recognizer: recognizer,
      style: hit
          ? (style ?? const TextStyle()).copyWith(
              backgroundColor: const Color(0x88F5B82E),
            )
          : style,
    );
    final children = <TextSpan>[];
    var start = 0;
    for (final m in RegExp(r'\S+').allMatches(text)) {
      if (!words.contains(
        ArabicSearchNormalizer.normalize(
          m[0]!.replaceAll(RegExp(r'[\u034F\u08F0-\u08FF]'), ''),
        ),
      )) {
        continue;
      }
      if (start < m.start) {
        children.add(part(text.substring(start, m.start), false));
      }
      children.add(part(m[0]!, true));
      start = m.end;
    }
    if (start < text.length) children.add(part(text.substring(start), false));
    return TextSpan(children: children, semanticsLabel: semanticsLabel);
  }
}

class SearchFlash extends StatefulWidget {
  final AyahMatch? match;
  final Widget child;
  const SearchFlash({super.key, required this.match, required this.child});
  static AyahMatch? of(BuildContext context, Ayah ayah) {
    final match = context
        .dependOnInheritedWidgetOfExactType<_MatchScope>()
        ?.match;
    return match?.id == ayah.id ? match : null;
  }

  @override
  State<SearchFlash> createState() => _SearchFlashState();
}

class _SearchFlashState extends State<SearchFlash> {
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(SearchFlash old) {
    super.didUpdateWidget(old);
    if (old.match != widget.match) _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = widget.match == null
        ? null
        : Timer(const Duration(seconds: 4), _dismiss);
  }

  void _dismiss() {
    _timer?.cancel();
    setState(() => _timer = null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _timer == null ? null : (_) => _dismiss(),
    child: _MatchScope(
      match: _timer == null ? null : widget.match,
      child: widget.child,
    ),
  );
}

class _MatchScope extends InheritedWidget {
  final AyahMatch? match;
  const _MatchScope({required this.match, required super.child});
  @override
  bool updateShouldNotify(_MatchScope old) => match != old.match;
}
