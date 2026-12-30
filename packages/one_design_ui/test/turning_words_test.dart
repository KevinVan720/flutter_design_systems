// The words of a piece that is filled as it is chosen can be read in every frame: they
// change colour when both colours read on what is drawn.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:one_design_ui/src/face/surface.dart';
import 'package:ui_core/ui_core.dart';

import 'support.dart';

/// The colour the piece under [word] is drawn in.
Color _fill(WidgetTester tester, Finder word) {
  final canvas = TestRecordingCanvas();
  tester
      .renderObject<RenderOneSurface>(
        find
            .ancestor(
              of: word,
              matching: find.byElementPredicate(
                (e) =>
                    e.renderObject is RenderOneSurface &&
                    e is RenderObjectElement,
              ),
            )
            .first,
      )
      .paint(TestRecordingPaintingContext(canvas), Offset.zero);
  for (final call in canvas.invocations) {
    if (call.invocation.memberName
        case #drawRRect ||
            #drawPath ||
            #drawRSuperellipse ||
            #drawCircle ||
            #drawDRRect) {
      return (call.invocation.positionalArguments.last as Paint).color;
    }
  }
  return const Color(0x00000000);
}

void main() {
  final pieces = <String, (Widget Function(bool on), String)>{
    'a button that stays on': (
      (on) => OneIconButton(
        icon: const Text('B'),
        semanticLabel: 'Bold',
        isSelected: on,
        onPressed: () {},
      ),
      'B',
    ),
    'a step': (
      (on) => OneStepProgress(
        steps: const ['Route', 'Pay'],
        currentStep: on ? 1 : 0,
      ),
      '2',
    ),
  };

  for (final MapEntry(key: name, value: (build, word)) in pieces.entries) {
    testWidgets('$name can be read as it is chosen', (tester) async {
      late StateSetter change;
      var on = false;
      await show(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            change = setState;
            return build(on);
          },
        ),
      );
      final words = find.text(word);
      final page = OneTheme.of(tester.element(words)).colors.card;

      for (final to in [true, false]) {
        // How many frames the word is faint in: grey words and white ones
        // are both so for a moment, half way.
        var low = 0;
        change(() => on = to);
        for (var frame = 0; frame < 40; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          final ink = tester
              .renderObject<RenderParagraph>(words)
              .text
              .style!
              .color!;
          final ground = Color.alphaBlend(_fill(tester, words), page);
          if (RawPalette.contrastRatio(Color.alphaBlend(ink, ground), ground) <
              2.2) {
            low++;
          }
        }
        expect(low, lessThan(3), reason: to ? 'chosen' : 'let go');
      }
    });
  }
}
