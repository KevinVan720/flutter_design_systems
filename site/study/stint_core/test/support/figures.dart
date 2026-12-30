import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

// Hours, minutes, a clock's time and one count of another, in the four languages.
final _counted = RegExp(
  r'\p{Nd}[\s\u{2060}]*(h|m|min|小|分|س|د)(?!\p{L}\p{L})|\p{Nd}:\p{Nd}|'
  r'\p{Nd}\s*(/|of|de|من)\s*\p{Nd}',
  unicode: true,
);

/// The lines on the page now that count something and are cut, with dots or
/// without: the figure or what it counts is gone.
Iterable<String> cutFigures(WidgetTester tester) sync* {
  for (final words in tester.allRenderObjects.whereType<RenderParagraph>()) {
    if (!words.attached || !words.hasSize) continue;
    final said = words.text.toPlainText();
    if (!said.contains(_counted)) continue;
    final one = words.maxLines == 1 || !words.softWrap;
    final wide = one ? words.getMaxIntrinsicWidth(double.infinity) : 0;
    if (words.didExceedMaxLines ||
        words.overflow != TextOverflow.visible && wide > words.size.width + 1) {
      yield '"$said", in ${words.size.width.round()}';
    }
  }
}

/// How high the first letter of [said] is drawn, wherever that stands alone, from
/// the top of the page down.
List<double> drawnHigh(WidgetTester tester, String said) {
  String plain(String text) => text.replaceAll(RegExp(r'\s'), ' ').trim();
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
