// An empty checkbox is told from what it stands on by its edge alone: 3:1 at the
// least, on paper, on a page and on a window's face, in light and in dark, raised
// (Platinum) and sunken (Chisel). A radio on paper too.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support/painted.dart';

const _frame = ValueKey('frame');

void main() {
  for (final brightness in Brightness.values) {
    for (final appearance in RetroDesktopAppearance.values) {
      for (final part in ['checkbox', 'radio']) {
        testWidgets('${brightness.name}, ${appearance.name}: an empty $part has '
            'an edge', (tester) async {
          tester.view
            ..physicalSize = const Size(200, 80)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final theme = RetroDesktopThemeData.classic(brightness)
              .copyWith(appearance: appearance);
          final c = theme.colors;
          // A radio's round line is smoothed: at one pixel a unit fewer of its
          // pixels are the line's own, and on grey none.
          final box = part == 'checkbox', least = box ? 24 : 8;
          for (final (name, ground) in [
            ('paper', c.paper),
            if (box) ('a page', c.platinum),
            if (box) ("a window's face", c.platinumLight),
          ]) {
            await tester.pumpWidget(
              Directionality(
                textDirection: TextDirection.ltr,
                child: MediaQuery(
                  data: const MediaQueryData(size: Size(200, 80)),
                  child: RetroDesktopTheme(
                    data: theme,
                    child: RepaintBoundary(
                      key: _frame,
                      child: ColoredBox(
                        color: ground,
                        child: Center(
                          child: box
                              ? RetroDesktopCheckbox(
                                  value: false,
                                  onChanged: (_) {},
                                  semanticLabel: 'Done',
                                )
                              : RetroDesktopRadioGroup<int>(
                                  labelText: 'Stage',
                                  showLabel: false,
                                  value: null,
                                  onChanged: (_) {},
                                  options: const [RetroDesktopRadio(0, '')],
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            final drawn = await paintedPixels(tester, find.byKey(_frame));
            final under = paintedLuminance(drawn[0], drawn[1], drawn[2]);
            // The share of the box's edge, about 50 pixels round, that stands
            // out: its two lit or its two shaded sides at the least.
            var clear = 0;
            for (var i = 0; i < drawn.length; i += 4) {
              final here = paintedLuminance(
                drawn[i],
                drawn[i + 1],
                drawn[i + 2],
              );
              final ratio =
                  (math.max(here, under) + .05) / (math.min(here, under) + .05);
              if (ratio >= 3) clear++;
            }
            expect(clear, greaterThanOrEqualTo(least), reason: 'on $name');
          }
        });
      }
    }
  }
}
