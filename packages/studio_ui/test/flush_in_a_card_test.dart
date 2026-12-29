// What lies flush in a panel or a display, a picture or rows, takes its
// corners and leaves its edge line clear. Drawn over the whole box, it covered
// both. One with room round what it holds cuts nothing.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';

const _shot = Key('shot');
const double _scale = 2;
const _flush = Color(0xFF00A0A0);

typedef _Make = Widget Function(
  Widget child, {
  EdgeInsets? padding,
  StudioStyle? style,
});

// Each card, and the radius the theme gives its corners.
final _cards = <String, (_Make, double Function(StudioThemeData theme))>{
  'a panel': (
    (child, {padding, style}) =>
        StudioPanel(padding: padding, style: style, child: child),
    (theme) => theme.radiusPanel,
  ),
  'a display': (
    (child, {padding, style}) =>
        StudioDisplay(padding: padding, style: style, child: child),
    (theme) => theme.radiusDisplay,
  ),
};

final _themes = <String, StudioThemeData>{
  for (final (name, theme) in [
    ('light mode', StudioThemeData.light()),
    ('dark mode', StudioThemeData.dark()),
  ]) ...{
    name: theme,
    '$name with rounder corners': theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(
        corners: const RawCornerScale(
          extraSmall: 5,
          small: 8,
          medium: 9,
          large: 13,
          extraLarge: 15,
        ),
      ),
    ),
  },
};

Future<void> _show(
  WidgetTester tester,
  StudioThemeData theme,
  Widget card, {
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(320, 240);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _shot,
      child: StudioApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        darkTheme: theme,
        home: Directionality(
          textDirection: direction,
          child: Center(child: card),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<List<int>> _pixels(WidgetTester tester) async {
  final page = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final bytes = await tester.runAsync(() async {
    final image = await page.toImage(pixelRatio: _scale);
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint32List();
  });
  return bytes!;
}

// What a card holds: 200 by 110, in [color].
Widget _content(Color color) => SizedBox(
  key: const Key('content'),
  width: 200,
  height: 110,
  child: ColoredBox(color: color),
);

void main() {
  for (final MapEntry(key: name, value: (card, radiusIn)) in _cards.entries) {
    for (final MapEntry(key: look, value: theme) in _themes.entries) {
      final radius = radiusIn(theme);
      for (final direction in TextDirection.values) {
        testWidgets('$name in $look, ${direction.name}: what lies flush in it '
            'leaves its edge whole', (tester) async {
          // One corner of its own, as a card at the head of a list has.
          for (final style in [
            null,
            const StudioStyle(
              corners: WidgetStatePropertyAll(
                RawCorners(topStart: RawCorner.none),
              ),
            ),
          ]) {
            Future<List<int>> drawn(Color color) async {
              await _show(
                tester,
                theme,
                card(_content(color), padding: EdgeInsets.zero, style: style),
                direction: direction,
              );
              return _pixels(tester);
            }

            final empty = await drawn(const Color(0x00000000));
            final full = await drawn(_flush);
            final box = tester.getRect(find.byKey(const Key('content')));
            final square = style == null
                ? null
                : direction == TextDirection.ltr
                ? box.topLeft
                : box.topRight;
            Radius at(Offset corner) =>
                corner == square ? Radius.zero : Radius.circular(radius);
            final inside = RRect.fromRectAndCorners(
              box,
              topLeft: at(box.topLeft),
              topRight: at(box.topRight),
              bottomLeft: at(box.bottomLeft),
              bottomRight: at(box.bottomRight),
            ).deflate(theme.shapeScheme.stroke ?? 1);
            // A pixel's own width, for the edge the cut is drawn with.
            final outer = inside.inflate(1 / _scale);
            final inner = inside.deflate(1 / _scale);
            final row = (320 * _scale).round();
            final flush = _flush.toARGB32();
            final ink =
                (flush & 0xFF00FF00) |
                ((flush & 0xFF) << 16) |
                ((flush >> 16) & 0xFF);
            var past = 0;
            var short = 0;
            for (var i = 0; i < full.length; i++) {
              final point = Offset(i % row + 0.5, i ~/ row + 0.5) / _scale;
              if (!outer.contains(point) && full[i] != empty[i]) past++;
              if (inner.contains(point) && full[i] != ink) short++;
            }
            expect(past, 0, reason: 'pixels over its edge');
            expect(short, 0, reason: 'pixels left bare inside it');
          }
        });
      }

      testWidgets('$name in $look: with room round it nothing is cut', (
        tester,
      ) async {
        await _show(
          tester,
          theme,
          card(
            const SizedBox(
              width: 160,
              height: 60,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    right: -40,
                    top: -40,
                    child: SizedBox.square(
                      key: Key('mark'),
                      dimension: 24,
                      child: ColoredBox(color: _flush),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        final mark = tester.getRect(find.byKey(const Key('mark')));
        final pixels = await _pixels(tester);
        final row = (320 * _scale).round();
        int pixel(Offset at) =>
            pixels[(at.dy * _scale).floor() * row + (at.dx * _scale).floor()];
        final ink = pixel(mark.center);
        for (final corner in [
          mark.topLeft + const Offset(1, 1),
          mark.topRight + const Offset(-1, 1),
          mark.bottomLeft + const Offset(1, -1),
          mark.bottomRight + const Offset(-1, -1),
        ]) {
          expect(pixel(corner), ink);
        }
      });
    }

    testWidgets('$name keeps what stands in it when its room changes', (
      tester,
    ) async {
      final theme = _themes.values.first;
      Widget held(EdgeInsets? padding) => card(
        const SizedBox(width: 200, child: _Kept(key: Key('kept'))),
        padding: padding,
      );
      await _show(tester, theme, held(EdgeInsets.zero));
      final state = tester.state(find.byKey(const Key('kept')));
      await _show(tester, theme, held(const EdgeInsets.all(24)));
      expect(tester.state(find.byKey(const Key('kept'))), same(state));
    });
  }
}

class _Kept extends StatefulWidget {
  const _Kept({super.key});

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  @override
  Widget build(BuildContext context) => const SizedBox(height: 40);
}
