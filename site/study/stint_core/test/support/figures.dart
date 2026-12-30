import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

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
