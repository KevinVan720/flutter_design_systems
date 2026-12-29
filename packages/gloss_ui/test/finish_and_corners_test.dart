// In a theme of an app's own every part takes the finish and the corners: a
// switch that is off is as warm as the page it stands on, and a message's bubble
// is as square as the cards. Both kept Gloss's own, a cool grey and 18.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_parts.dart';

import 'state_paint.dart';

void main() {
  const finish = Color(0xFFE1CDB8);

  for (final brightness in Brightness.values) {
    testWidgets('a switch that is off, in ${brightness.name} mode', (
      tester,
    ) async {
      Future<double> warmth(GlossThemeData theme) async {
        await tester.pumpWidget(
          _app(theme, GlossSwitch(value: false, onChanged: (_) {})),
        );
        await tester.pumpAndSettle();
        // The slot at its free end, beside the bead.
        final face = await paintOf(tester, find.byType(GlossSwitch), around: 0);
        final at = 4 * (face.height ~/ 2 * face.width + face.width ~/ 2 + 12);
        return (face.rgba[at] - face.rgba[at + 2]) / 255;
      }

      final own = await warmth(GlossThemeData.jade(brightness));
      final warm = await warmth(
        GlossThemeData.from(
          gel: const Color(0xFF783F74),
          finish: finish,
          brightness: brightness,
        ),
      );
      expect(own, lessThan(0));
      expect(warm, greaterThan(0));
    });
  }

  testWidgets("a message's bubble has the theme's corners", (tester) async {
    Future<Set<double?>> corners(GlossThemeData theme) async {
      await tester.pumpWidget(
        _app(
          theme,
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlossMessageBubble(side: RawChatSide.incoming, text: 'Hello'),
              GlossMessageBubble(side: RawChatSide.outgoing, text: 'Hello'),
              GlossMessageBubble(
                side: RawChatSide.outgoing,
                text: 'Hello',
                status: RawChatStatus.failed,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      return {
        for (final surface in tester.widgetList<GlossSurface>(
          find.descendant(
            of: find.byType(GlossMessageBubble),
            matching: find.byType(GlossSurface),
          ),
        ))
          surface.decoration.radius,
      };
    }

    final own = GlossThemeData.jade(Brightness.light);
    expect(await corners(own), {18});
    final square = GlossThemeData.defaultShapeScheme;
    expect(
      await corners(
        own.copyWith(
          shapeScheme: square.copyWith(
            corners: square.corners.copyWith(large: 4),
          ),
        ),
      ),
      {4},
    );
  });
}

Widget _app(GlossThemeData theme, Widget child) => stage(
  GlossApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    darkTheme: theme,
    home: Center(child: child),
  ),
);
