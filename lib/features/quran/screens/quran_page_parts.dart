part of 'quran_page_view.dart';

/// أجزاء صفحة المصحف: الرأس والتذييل ونص الآيات.
extension _QuranPageParts on _QuranPageViewState {
  /// حروف Digital Khatt أصغر من غيرها بالحجم نفسه.
  static const _madinahScale = 1.12;

  /// أيقونات ما على الآية بألوانها: فاصل، وخاطرة، وتدبر، وحفظ.
  List<(IconData, Color)> _ayahMarkers(
    UserDataStore storage,
    Set<String> memorized,
    bool isDark,
    int surah,
    int ayah,
  ) {
    final gold = isDark ? AppColors.darkAccentGold : AppColors.lightAccentGold;
    final reflection = storage.getTadbeer(surah, ayah);
    return [
      if (storage.isBookmarked(surah, ayah))
        (
          AppIcons.bookmarkSimpleFill,
          isDark ? AppColors.darkAccentGold : AppColors.lightPrimary,
        ),
      if (storage.getNotesForAyah(surah, ayah).isNotEmpty)
        (AppIcons.notePencil, gold),
      if (reflection != null && !reflection.isEmpty)
        (AppIcons.flowerLotusFill, gold),
      if (memorized.contains('$surah:$ayah'))
        (AppIcons.brainFill, AppColors.statusSuccess),
    ];
  }

  /// صفحة مصحف المدينة: الترويسة والأسطر المطبوعة والتذييل.
  Widget _buildQcfPage(
    BuildContext context, {
    required int pageNumber,
    required Surah surah,
    required int juzNumber,
    required List<MarginStampData> marginStamps,
    required bool isDark,
    required MushafPalette palette,
    required UserDataStore storage,
    required double fontSize,
    required Widget fallback,
  }) {
    final memorized = HifzStore.ids();
    return RepaintBoundary(
      // يُصغَّر المحتوى داخل الإطار بعد توزيع الأسطر، فتظل الكلمات في أماكنها.
      child: Transform.scale(
        scale: 0.98,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showHeader)
              _buildPageHeader(
                context,
                surah: surah,
                juzNumber: juzNumber,
                isDark: isDark,
                palette: palette,
                marginStamps: marginStamps,
              )
            else
              const SizedBox(height: 4),
            const SizedBox(height: 4),
            Expanded(
              child: QcfPageBody(
                pageNumber: pageNumber,
                // الصفحة المطبوعة تتسع للشاشة وحدها؛ ولا يكبّرها إلا حجم صريح (في
                // الاختبارات).
                zoom: widget.fontSize == null
                    ? 1
                    : fontSize / UserSettings.defaultQuranFontSize,
                textColor: palette.text,
                numberColor: palette.frame,
                markerColor: isDark
                    ? AppColors.darkAccentGold
                    : AppColors.lightAccentGold,
                backgroundFor: (s, a) {
                  final selected = widget.selectedAyah;
                  if (selected != null &&
                      selected.surahNumber == s &&
                      selected.ayahNumber == a) {
                    return isDark
                        ? AppColors.darkSelectedAyah
                        : const Color(0x36B89745);
                  }
                  final highlight = storage.getHighlight(s, a);
                  if (highlight == null) return null;
                  final base = AppColors.highlightAt(highlight.colorIndex);
                  return base.withValues(alpha: isDark ? 0.35 : 0.25);
                },
                markersFor: (s, a) =>
                    _ayahMarkers(storage, memorized, isDark, s, a),
                recognizerFor: _getOrCreateRecognizer,
                fallback: fallback,
              ),
            ),
            const SizedBox(height: 4),
            if (widget.showFooter)
              _buildPageFooter(
                context,
                pageNumber: pageNumber,
                isDark: isDark,
                palette: palette,
              )
            else
              const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  /// الترويسة: اسم السورة ورقم الجزء وعلامات الهامش إن وُجدت.
  Widget _buildPageHeader(
    BuildContext context, {
    required Surah surah,
    required int juzNumber,
    required bool isDark,
    required MushafPalette palette,
    List<MarginStampData> marginStamps = const [],
  }) {
    final frameColor = palette.frame;
    final headerColor = isDark ? AppColors.darkTextPrimary : palette.frame;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: frameColor.withValues(alpha: isDark ? 0.35 : 0.45),
            width: 0.75,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '❖ ',
                  style: TextStyle(
                    fontSize: 7.5,
                    color: frameColor.withValues(alpha: 0.8),
                  ),
                ),
                Flexible(
                  child: Text(
                    'سُورَةُ ${surah.name}',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: headerColor,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (marginStamps.isNotEmpty) ...[
            const SizedBox(width: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: marginStamps
                  .map(
                    (stamp) => MarginStampMedallion(
                      stamp: stamp,
                      isDark: isDark,
                      palette: palette,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(width: 4),
          ] else
            const SizedBox(width: 4),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    'الجزء ${ArabicSearchNormalizer.toArabicDigits(juzNumber)}',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: headerColor,
                      height: 1.2,
                    ),
                  ),
                ),
                Text(
                  ' ❖',
                  style: TextStyle(
                    fontSize: 7.5,
                    color: frameColor.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// التذييل: رقم الصفحة بالأرقام العربية.
  Widget _buildPageFooter(
    BuildContext context, {
    required int pageNumber,
    required bool isDark,
    required MushafPalette palette,
  }) {
    final frameColor = palette.frame;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: frameColor.withValues(alpha: isDark ? 0.35 : 0.45),
            width: 0.75,
          ),
        ),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: frameColor.withValues(alpha: isDark ? 0.45 : 0.55),
              width: 0.7,
            ),
            color:
                (isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurface)
                    .withValues(alpha: 0.35),
          ),
          child: Text(
            ArabicSearchNormalizer.toArabicDigits(pageNumber),
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightPrimary,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  /// الصفحتان الافتتاحيتان (الفاتحة وأول البقرة) متمركزتين داخل إطار المصحف.
  Widget _buildOpeningPageContent({
    required BuildContext context,
    required List<_SurahPageBlock> blocks,
    required double fontSize,
    required bool isDark,
    required UserDataStore storage,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final block in blocks) ...[
            if (block.isStartOfSurah) ...[
              SurahHeaderBanner(
                surah: QuranRepository.instance.getSurah(block.surahNumber),
              ),
              const SizedBox(height: 4),
              if (block.surahNumber != 1 && block.surahNumber != 9) ...[
                const BismillahBanner(),
                const SizedBox(height: 6),
              ],
            ],
            _buildAyahs(
              context: context,
              ayahs: block.ayahs,
              fontSize: fontSize,
              isDark: isDark,
              storage: storage,
              isCentered: true,
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  /// الصفحات العادية: ترويسات السور والبسملة والآيات المتصلة.
  Widget _buildStandardPageContent({
    required BuildContext context,
    required List<_SurahPageBlock> blocks,
    required double fontSize,
    required bool isDark,
    required UserDataStore storage,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final block in blocks) ...[
          if (block.isStartOfSurah) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SurahHeaderBanner(
                surah: QuranRepository.instance.getSurah(block.surahNumber),
              ),
            ),
            if (block.surahNumber != 1 && block.surahNumber != 9) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 3),
                child: BismillahBanner(),
              ),
            ],
          ],
          _buildAyahs(
            context: context,
            ayahs: block.ayahs,
            fontSize: fontSize,
            isDark: isDark,
            storage: storage,
            isCentered: false,
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }

  /// آيات السورة في الصفحة: فقرة واحدة، أو كل آية وحدها وبينها فاصل خفيف.
  Widget _buildAyahs({
    required BuildContext context,
    required List<Ayah> ayahs,
    required double fontSize,
    required bool isDark,
    required UserDataStore storage,
    required bool isCentered,
  }) {
    Widget paragraph(List<Ayah> ayahs) => _buildAyahsParagraph(
      context: context,
      ayahs: ayahs,
      fontSize: fontSize,
      isDark: isDark,
      storage: storage,
      isCentered: isCentered,
    );
    if (storage.settings.mushafStyle != MushafStyle.ayahs) {
      return paragraph(ayahs);
    }
    final line = MushafPalette.of(
      isDark: isDark,
      tone: storage.settings.mushafPaperTone,
    ).frame.withValues(alpha: 0.22);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, ayah) in ayahs.indexed) ...[
          if (i > 0) Divider(height: 13, thickness: 0.7, color: line),
          KeyedSubtree(
            key: ayah.id == widget.selectedAyah?.id ? _selectedAyahKey : null,
            child: paragraph([ayah]),
          ),
        ],
      ],
    );
  }

  /// فقرة الآيات المتصلة: أرقامها وتظليلها وشارات الفواصل والخواطر.
  Widget _buildAyahsParagraph({
    required BuildContext context,
    required List<Ayah> ayahs,
    required double fontSize,
    required bool isDark,
    required UserDataStore storage,
    required bool isCentered,
  }) {
    final textColor = MushafPalette.of(
      isDark: isDark,
      tone: storage.settings.mushafPaperTone,
    ).text;
    final goldColor = isDark
        ? AppColors.darkAccentGold
        : AppColors.lightAccentGold;
    final fontFamily = storage.settings.quranFontFamilyName;

    final madinah =
        storage.settings.quranFontFamily == QuranFontFamilyOption.madinah;
    final oneEach = storage.settings.mushafStyle == MushafStyle.ayahs;

    final spanChildren = <InlineSpan>[];
    // تُقرأ مرة للصفحة، وتُفحص لكل آية أدناه.
    final memorized = HifzStore.ids();

    for (final ayah in ayahs) {
      final isSelected = widget.selectedAyah?.id == ayah.id;
      final highlight = storage.getHighlight(ayah.surahNumber, ayah.ayahNumber);
      final markers = _ayahMarkers(
        storage,
        memorized,
        isDark,
        ayah.surahNumber,
        ayah.ayahNumber,
      );
      final hasIndicators = markers.isNotEmpty;

      // null حتى يجهز نص المدينة، فيظهر نص تنزيل بخطه مكانه.
      final glyphs = madinah ? QcfGlyphs.of(ayah) : null;
      final ayahText =
          glyphs?.words ?? _QuranPageViewState._formatAyahText(ayah.text);
      final rosetteText = glyphs != null
          ? '\u00A0${glyphs.endMark}'
          : '\u00A0﴿${ArabicSearchNormalizer.toArabicDigits(ayah.ayahNumber)}﴾';
      const trailingSpace = ' ';

      Color? highlightColor;
      if (isSelected) {
        highlightColor = isDark
            ? AppColors.darkSelectedAyah
            : const Color(0x36B89745);
      } else if (highlight != null) {
        final baseColor = AppColors.highlightAt(highlight.colorIndex);
        highlightColor = isDark
            ? baseColor.withValues(alpha: 0.35)
            : baseColor.withValues(alpha: 0.25);
      }

      final recognizer = _getOrCreateRecognizer(ayah);

      spanChildren.add(
        AyahMatch.render(
          match: SearchFlash.of(context, ayah),
          text: ayahText,
          semanticsLabel: glyphs == null ? null : ayah.text,
          recognizer: recognizer,
          style: glyphs == null
              ? TextStyle(color: textColor, backgroundColor: highlightColor)
              : glyphs
                    .style(
                      fontSize: fontSize * _madinahScale,
                      height: 1.95,
                      color: textColor,
                    )
                    .copyWith(
                      wordSpacing: fontSize * 0.3,
                      backgroundColor: highlightColor,
                    ),
        ),
      );
      spanChildren.add(
        TextSpan(
          text: rosetteText,
          semanticsLabel: glyphs == null
              ? null
              : ' ${ArabicSearchNormalizer.toArabicDigits(ayah.ayahNumber)}',
          recognizer: recognizer,
          style: TextStyle(
            fontFamily: glyphs == null
                ? 'ScheherazadeNew'
                : QcfPageBody.digitalKhattFamily,
            fontWeight: glyphs == null ? FontWeight.bold : null,
            fontSize: glyphs == null ? fontSize : fontSize * _madinahScale,
            height: 1.95,
            backgroundColor: highlightColor,
            color: isSelected
                ? (isDark ? const Color(0xFFDFCA94) : const Color(0xFF7A5C1E))
                : goldColor,
          ),
        ),
      );

      if (hasIndicators) {
        final iconSize = (fontSize * 0.62).clamp(13.0, 20.0);
        final iconCount = markers.length;
        final badgeWidth =
            4.0 + 12.0 + (iconCount * iconSize) + (iconCount > 1 ? 4.0 : 0.0);
        final badgeHeight = (iconSize + 6.0).clamp(18.0, 26.0);

        spanChildren.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: SizedBox(
              width: badgeWidth,
              height: badgeHeight,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 4.0),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (widget.onAyahLongPress != null) {
                      widget.onAyahLongPress!(ayah);
                    } else {
                      AyahRosette.show(context, ayah);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5.0,
                      vertical: 2.0,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkAccentGold.withValues(alpha: 0.16)
                          : AppColors.lightPrimary.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color:
                            (isDark
                                    ? AppColors.darkAccentGold
                                    : AppColors.lightAccentGold)
                                .withValues(alpha: isDark ? 0.45 : 0.55),
                        width: 0.8,
                      ),
                    ),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < markers.length; i++) ...[
                              if (i > 0) const SizedBox(width: 3.0),
                              Icon(
                                markers[i].$1,
                                size: iconSize,
                                color: markers[i].$2,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      spanChildren.add(const TextSpan(text: trailingSpace));
    }

    final rootSpan = TextSpan(
      style: TextStyle(
        fontFamily: fontFamily,
        fontSize: fontSize,
        height: 1.95,
        color: textColor,
      ),
      children: spanChildren,
    );

    return Text.rich(
      rootSpan,
      textAlign: isCentered
          ? TextAlign.center
          : (oneEach ? TextAlign.start : TextAlign.justify),
      textDirection: TextDirection.rtl,
      textHeightBehavior: const TextHeightBehavior(
        applyHeightToFirstAscent: false,
        applyHeightToLastDescent: false,
      ),
    );
  }
}
