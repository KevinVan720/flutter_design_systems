import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

// Hours, minutes, a clock's time and one count of another, in the four languages.
final _counted = RegExp(
  r'\p{Nd}[\s\u{2060}]*(h|m|min|小|分|س|د)(?!\p{L}\p{L})|\p{Nd}:\p{Nd}|'
  r'\p{Nd}\s*(/|of|de|من)\s*\p{Nd}',
  unicode: true,
);

// A day of a month, in the four languages.
final _date = () {
  final months = [
    for (final language in StintLanguage.values)
      if (language != StintLanguage.zh) ...StintWords(language).monthNames,
  ].join('|');
  return RegExp(
    '\\p{Nd}\\s($months)|($months)\\s\\p{Nd}|\\p{Nd}\\u{2060}?月',
    unicode: true,
  );
}();

// Word joiners, isolates and the marks of a direction.
final _unseen = RegExp(
  r'[\u{200b}-\u{200f}\u{2060}\u{2066}-\u{2069}]',
  unicode: true,
);

/// The lines on the page now that count something and are cut, with dots or
/// without: the figure or what it counts is gone.
///
/// A mark that shows nothing splits a line for the text engine: it cuts what
/// follows by as much as the letters are set closer, the last stroke of "钟".
Iterable<String> cutFigures(WidgetTester tester) sync* {
  for (final words in tester.allRenderObjects.whereType<RenderParagraph>()) {
    if (!words.attached || !words.hasSize) continue;
    final said = words.text.toPlainText();
    if (!said.contains(_counted) && !said.contains(_date)) continue;
    // A letter none of the fonts has is drawn as a wide box here.
    if (said.contains(_arabic) && _boxes(words.text.style)) continue;
    if (said.contains(_unseen) && _closer(words.text) > .025) {
      yield '"$said", its last letter';
      continue;
    }
    final one = words.maxLines == 1 || !words.softWrap;
    final wide = one ? words.getMaxIntrinsicWidth(double.infinity) : 0;
    if (words.didExceedMaxLines ||
        words.overflow != TextOverflow.visible && wide > words.size.width + 1) {
      yield '"$said", in ${words.size.width.round()}';
    }
  }
}

final _arabic = RegExp(r'(?=\p{L})\p{Script=Arabic}', unicode: true);

// Whether [style] has no Arabic letters: a narrow one is as wide as a wide one.
bool _boxes(TextStyle? style) {
  double wide(String letter) {
    final line = TextPainter(
      text: TextSpan(text: letter, style: style),
      textDirection: TextDirection.rtl,
    )..layout();
    final width = line.width;
    line.dispose();
    return width;
  }

  return wide('ا') == wide('ص');
}

// How much closer than usual the letters of [text] are set, of their size.
double _closer(InlineSpan text) {
  final style = text.style;
  return -(style?.letterSpacing ?? 0) / (style?.fontSize ?? 14);
}

/// How high the first letter of [said] is drawn, wherever that stands alone, from
/// the top of the page down.
List<double> drawnHigh(WidgetTester tester, String said) {
  // A figure on one line is drawn without the joiners it is written with.
  final joiner = RegExp(r'\u{2060}', unicode: true);
  String plain(String text) =>
      text.replaceAll(joiner, '').replaceAll(RegExp(r'\s'), ' ').trim();
  final all = <Rect>[
    for (final words in tester.allRenderObjects.whereType<RenderParagraph>())
      if (words.attached &&
          words.hasSize &&
          plain(words.text.toPlainText()) == plain(said))
        if (words.getBoxesForSelection(
              const TextSelection(baseOffset: 0, extentOffset: 1),
            )
            case [final first, ...])
          MatrixUtils.transformRect(words.getTransformTo(null), first.toRect()),
  ]..sort((a, b) => a.top.compareTo(b.top));
  return [for (final letter in all) letter.height];
}
