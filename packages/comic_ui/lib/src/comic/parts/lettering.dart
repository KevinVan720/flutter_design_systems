/// How large the text of controls gets with the user's text size.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../fonts.dart' show comicFontFamily;
import 'lettering_reach.dart';

/// The largest text size of a control's label, however large the user's text
/// size is.
const double comicLetteringMost = 32;

/// How many times larger the text of a calendar gets at most.
const double comicCalendarScaleMost = 2;

/// How many times larger the text of a time picker gets at most.
const double comicTimeScaleMost = 2;

/// How many times larger the labels of a chart's scale get at most.
const double comicScaleLabelsMost = 1.3;

/// The user's text size for [style], up to [comicLetteringMost].
TextScaler comicLetteringScaler(BuildContext context, TextStyle style) {
  final scaler = MediaQuery.textScalerOf(context);
  final size = style.fontSize ?? 14;
  if (size >= comicLetteringMost) return TextScaler.noScaling;
  return scaler.clamp(maxScaleFactor: comicLetteringMost / size);
}

/// Whether [text] has letters that are written from right to left, such as
/// Arabic or Hebrew.
bool comicRightToLeftScript(String text) => _rightToLeft.hasMatch(text);

/// [style] for [words].
///
/// Text that is written from right to left gets the text typeface, as the
/// display typeface doesn't have its letters. Accents get the line height they
/// need.
TextStyle comicDisplayFor(String words, TextStyle style, {Locale? locale}) =>
    comicRightToLeftScript(words)
    ? style.copyWith(
        fontFamily:
            style.fontFamilyFallback
                ?.where((family) => family != rawKeySignsFamily)
                .firstOrNull ??
            style.fontFamily,
        fontFamilyFallback: rawWithKeySigns(const []),
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
      )
    : comicMarkedLeading(words, style, locale: locale);

/// The line height that [words] need in the display typeface so that their
/// accents don't touch the line above, as a multiple of the text size. Null
/// when there are no accents.
double? comicMarkedPitch(String words, {Locale? locale}) {
  var marked = false;
  var top = comicPlainReach[0], bottom = comicPlainReach[1];
  // The parts set the lettering in capitals; a lowercase letter's marks are measured too.
  for (final text in {
    words,
    words.toUpperCase(),
    upperCaseFor(words, locale),
  }) {
    for (final rune in text.runes) {
      final letter = _letterReach[rune];
      final reach = letter ?? _signReach[rune];
      if (reach == null) continue;
      marked = marked || letter != null;
      top = math.max(top, reach.$1);
      bottom = math.max(bottom, reach.$2);
    }
  }
  return marked ? (top + bottom) / 100 + _hair : null;
}

/// [style] with the line height that the accents in [words] need.
TextStyle comicMarkedLeading(String words, TextStyle style, {Locale? locale}) {
  if (style.fontFamily != comicFontFamily('Bangers')) return style;
  final pitch = comicMarkedPitch(words, locale: locale);
  final size = style.fontSize ?? 14;
  if (pitch == null || (style.height ?? 0) >= pitch) return style;
  return style.copyWith(height: (size * pitch).ceilToDouble() / size);
}

/// The space between two lines with accents, as a multiple of the text size.
const double _hair = .02;

final Map<int, (int, int)> _letterReach = _byRune(comicMarkedLetterReach);
final Map<int, (int, int)> _signReach = _byRune(comicReachingSignReach);

Map<int, (int, int)> _byRune(List<(int, int, String)> table) => {
  for (final (top, bottom, glyphs) in table)
    for (final rune in glyphs.runes) rune: (top, bottom),
};

final RegExp _rightToLeft = RegExp('[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]');

/// The colour for letters on [background]: [wanted], or, when that is hard to
/// read, the best one of [colors].
Color comicColorOn(Color background, Color wanted, Iterable<Color> colors) {
  var best = wanted;
  for (final color in colors) {
    if (RawPalette.contrastRatio(color, background) >
        RawPalette.contrastRatio(best, background)) {
      best = color;
    }
  }
  return RawPalette.contrastRatio(wanted, best) <
          RawPalette.contrastRatio(wanted, background)
      ? wanted
      : best;
}

/// Gives the lines of large titles a solid colour behind them.
class ComicPrintBackground extends InheritedWidget {
  /// A background of [color] for the titles in [child].
  const ComicPrintBackground(this.color, {super.key, required super.child});

  /// The colour.
  final Color color;

  /// The colour at [context]; null for none.
  static Color? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicPrintBackground>()?.color;

  @override
  bool updateShouldNotify(ComicPrintBackground oldWidget) =>
      color != oldWidget.color;
}
