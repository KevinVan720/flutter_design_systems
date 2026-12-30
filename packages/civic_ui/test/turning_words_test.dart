// What stands on a part that is chosen, or takes the typing, can be read in every
// frame on the way there.
import 'package:civic_ui/civic_ui.dart';
import 'package:civic_ui/src/civic/parts/paint.dart';
import 'package:civic_ui/src/civic/parts/segment_well.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  testWidgets('an icon button keeps its glyph readable as it is chosen, and '
      'pressed again', (tester) async {
    var bold = false;
    await tester.pumpWidget(
      CivicApp(
        brightness: Brightness.dark,
        home: Center(
          child: StatefulBuilder(
            builder: (context, setState) => CivicIconButton(
              icon: const Icon(LucideIcons.bold),
              semanticLabel: 'Bold',
              isSelected: bold,
              onPressed: () => setState(() => bold = !bold),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final glyph = find.byIcon(LucideIcons.bold);
    Color ground() => tester
        .widgetList<CustomPaint>(
          find.ancestor(of: glyph, matching: find.byType(CustomPaint)),
        )
        .map((paint) => paint.painter)
        .whereType<CivicSurfacePainter>()
        .first
        .fill;

    await tester.tap(glyph);
    await _expectRead(tester, glyph, ground);
    expect(bold, isTrue);
    final press = await tester.startGesture(tester.getCenter(glyph));
    await _expectRead(tester, glyph, ground);
    await press.cancel();
    await tester.pumpAndSettle();
  });

  testWidgets('the part of a time that takes the typing can be read as the '
      'yellow comes', (tester) async {
    await tester.pumpWidget(
      CivicApp(
        brightness: Brightness.dark,
        home: Center(
          child: CivicTimeInput(
            labelText: 'Arrival',
            value: const RawTimeOfDay(hour: 12, minute: 45),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final hour = find.descendant(
      of: find.byType(CivicDateSegment).first,
      matching: find.byType(RichText),
    );
    await tester.tap(hour);
    await _expectRead(
      tester,
      hour,
      () =>
          (tester
                      .widget<DecoratedBox>(
                        find
                            .ancestor(
                              of: hour,
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as BoxDecoration)
              .color!,
    );
  });
}

Future<void> _expectRead(
  WidgetTester tester,
  Finder words,
  Color Function() ground,
) async {
  final page = tester.element(words).civicTheme.background;
  for (var frame = 0; frame < 30; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
    final ink = tester
        .renderObject<RenderParagraph>(
          find.descendant(
            of: words,
            matching: find.byType(RichText),
            matchRoot: true,
          ),
        )
        .text
        .style!
        .color!;
    expect(
      RawPalette.contrastRatio(ink, Color.alphaBlend(ground(), page)),
      greaterThan(3),
      reason: 'frame $frame',
    );
  }
}
