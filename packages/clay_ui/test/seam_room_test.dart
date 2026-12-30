// A theme that keeps the band along a slab's lower edge crisp (a cushion's seam) draws it as the slab's foot: what
// stands in a card or a group keeps the same room above that foot as it has under the upper edge. Where the shade falls
// softly there is no foot, and the room is the same above and below.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const child = SizedBox(key: Key('child'), width: 200, height: 80);
  ClayThemeData themeOf(ClayRelief relief) =>
      ClayThemeData.clay(Brightness.light)
          .copyWith(light: ClayLight.top, relief: relief);

  Future<(double, double)> room(
    WidgetTester tester,
    ClayRelief relief,
    Widget slab,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ClayTheme(
          data: themeOf(relief),
          child: Center(child: SizedBox(width: 300, child: slab)),
        ),
      ),
    );
    final outer = tester.getRect(
      find
          .descendant(
            of: find.byWidget(slab),
            matching: find.byWidgetPredicate(
              (w) => w is ClaySurface || w is AnimatedClaySurface,
            ),
          )
          .first,
    );
    final inner = tester.getRect(find.byKey(const Key('child')));
    return (inner.top - outer.top, outer.bottom - inner.bottom);
  }

  for (final (name, slab, own) in [
    ('a card', const ClayCard(child: child), 20.0),
    ('a group', const ClayGroup(children: [child]), 0.0),
  ]) {
    testWidgets('$name keeps its room above a crisp seam', (tester) async {
      final (above, below) = await room(
        tester,
        const ClayRelief(edgeSoftness: 0),
        slab,
      );
      expect(above, own);
      // The most the shade reaches in, 8, by 1.1, by 1.4 from straight above.
      expect(below, moreOrLessEquals(own + 8 * 1.1 * 1.4, epsilon: .01));
    });

    testWidgets('$name has the same room all round with a soft shade', (
      tester,
    ) async {
      for (final relief in const [
        ClayRelief.standard,
        ClayRelief(softness: .45),
      ]) {
        final (above, below) = await room(tester, relief, slab);
        expect((above, below), (own, own));
      }
    });
  }

  testWidgets('a picture that fills a card covers its foot too', (
    tester,
  ) async {
    final (above, below) = await room(
      tester,
      const ClayRelief(edgeSoftness: 0),
      const ClayCard(padding: EdgeInsets.zero, child: child),
    );
    expect((above, below), (0, 0));
  });
}
