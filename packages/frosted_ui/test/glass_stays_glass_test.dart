import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

// A pane of glass shows the page behind it, also while its list is stretched at
// its end, as on Android; and in a layer of its own, where nothing is behind it,
// it is a thin pane. It turned solid grey in both.

const _size = Size(400, 600);

final _page = GlobalKey();

Widget _app(Widget home, {required bool dark}) => RepaintBoundary(
  key: _page,
  child: FrostedApp(
    debugShowCheckedModeBanner: false,
    theme: FrostedThemeData.opal(dark ? Brightness.dark : Brightness.light),
    home: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF8A70F0), Color(0xFFF080A8), Color(0xFFF0B060)],
        ),
      ),
      child: home,
    ),
  ),
);

/// The colours of the page [at] these places.
Future<List<Color>> _seen(WidgetTester tester, List<Offset> at) async {
  final page =
      _page.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final image = await page.toImage();
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    image.dispose();
    return [
      for (final Offset(:dx, :dy) in at)
        Color(
          0xFF000000 |
              bytes.getUint32(
                    (dy.round() * _size.width.round() + dx.round()) * 4,
                  ) >>
                  8,
        ),
    ];
  }))!;
}

/// How far [a] is from [b], in levels of the channel that is furthest.
double _apart(Color a, Color b) =>
    [
      a.r - b.r,
      a.g - b.g,
      a.b - b.b,
    ].map((by) => by.abs()).reduce((a, b) => a > b ? a : b) *
    255;

/// How much colour it has: 0 is a grey.
double _colour(Color c) {
  final all = [c.r, c.g, c.b]..sort();
  return (all.last - all.first) * 255;
}

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view
      ..devicePixelRatio = 1
      ..physicalSize = _size;
    addTearDown(view.reset);
  });

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('glass in a list that is stretched at its end, $mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          dark: dark,
          ListView(
            padding: const EdgeInsets.all(20),
            children: [
              for (var i = 0; i < 6; i++)
                const Padding(
                  padding: EdgeInsets.only(bottom: 20),
                  child: FrostedCard(child: SizedBox(height: 120)),
                ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final places = [
        for (final x in [60.0, 200.0, 340.0]) Offset(x, 300),
      ];
      for (final by in [300.0, -300.0]) {
        final list = tester.state<ScrollableState>(find.byType(Scrollable));
        list.position.jumpTo(by > 0 ? 0 : list.position.maxScrollExtent);
        await tester.pump();
        final card = [
          for (final card in find.byType(FrostedCard).evaluate())
            tester.getRect(find.byElementPredicate((e) => e == card)),
        ].firstWhere((card) => card.top > 100 && card.bottom < 500);
        final at = [
          for (final Offset(:dx) in places) Offset(dx, card.center.dy),
        ];
        final rest = await _seen(tester, at);

        final finger = await tester.startGesture(const Offset(200, 300));
        for (var i = 0; i < 10; i++) {
          await finger.moveBy(Offset(0, by / 10));
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(
          tester
              .widgetList<Transform>(find.byType(Transform))
              .any((t) => t.transform.storage[5] > 1.005),
          isTrue,
          reason: 'the list is stretched',
        );
        final held = await _seen(tester, at);
        for (final (i, colour) in held.indexed) {
          expect(_apart(colour, rest[i]), lessThan(4), reason: '$by, $i');
        }
        await finger.up();
        await tester.pumpAndSettle();
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('glass in a layer of its own is not grey, $mode', (
      tester,
    ) async {
      const card = Center(
        child: SizedBox.square(
          dimension: 300,
          child: FrostedCard(child: SizedBox.expand()),
        ),
      );
      for (final (name, faded) in [
        ('faded', const Opacity(opacity: .99, child: card)),
        (
          'filtered',
          ImageFiltered(
            imageFilter: ui.ImageFilter.matrix(
              Matrix4.diagonal3Values(1, 1.0001, 1).storage,
            ),
            child: card,
          ),
        ),
      ]) {
        await tester.pumpWidget(_app(dark: dark, faded));
        await tester.pumpAndSettle();
        for (final colour in await _seen(tester, const [
          Offset(90, 300),
          Offset(310, 300),
        ])) {
          expect(_colour(colour), greaterThan(20), reason: '$name $colour');
        }
      }
    });
  }

  testWidgets(
    'a list gives way at its ends as it does with Flutter’s own stretch',
    (tester) async {
      Widget list(AxisDirection direction, {required bool ours}) {
        final flat = axisDirectionToAxis(direction) == Axis.horizontal;
        return Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: _size),
            child: ScrollConfiguration(
              behavior: _Stretches(ours: ours),
              child: ListView(
                scrollDirection: axisDirectionToAxis(direction),
                reverse: axisDirectionIsReversed(direction),
                physics: const ClampingScrollPhysics(),
                children: [
                  for (var i = 0; i < 9; i++)
                    SizedBox(
                      key: ValueKey(i),
                      width: flat ? 150 : null,
                      height: flat ? null : 150,
                    ),
                ],
              ),
            ),
          ),
        );
      }

      Future<List<Rect>> places(
        AxisDirection direction, {
        required bool ours,
      }) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(list(direction, ours: ours));
        final flat = axisDirectionToAxis(direction) == Axis.horizontal;
        final seen = <Rect>[];
        Future<void> frames(int count) async {
          for (var i = 0; i < count; i++) {
            await tester.pump(const Duration(milliseconds: 16));
            for (final row in find.byType(SizedBox).evaluate()) {
              if (row.widget.key is ValueKey<int>) {
                seen.add(tester.getRect(find.byWidget(row.widget)));
              }
            }
          }
        }

        for (final sign in [1.0, -1.0]) {
          Offset by(double d) =>
              flat ? Offset(d * sign, 0) : Offset(0, d * sign);
          // Pulled past the end, held, let go, and caught on its way back.
          final finger = await tester.startGesture(const Offset(200, 300));
          for (var i = 0; i < 12; i++) {
            await finger.moveBy(
              by(25),
              timeStamp: Duration(milliseconds: 16 * i),
            );
            await frames(1);
          }
          await finger.up(timeStamp: const Duration(milliseconds: 200));
          await frames(5);
          final again = await tester.startGesture(const Offset(200, 300));
          for (var i = 0; i < 4; i++) {
            await again.moveBy(
              by(20),
              timeStamp: Duration(milliseconds: 16 * i),
            );
            await frames(1);
          }
          await again.up(timeStamp: const Duration(milliseconds: 400));
          await frames(60);
          // Flung from the middle to the end.
          await tester.fling(find.byType(ListView), by(200), 4000);
          await frames(90);
        }
        return seen;
      }

      for (final direction in AxisDirection.values) {
        final theirs = await places(direction, ours: false);
        final ours = await places(direction, ours: true);
        expect(ours.length, theirs.length);
        var most = 0.0;
        for (final (i, box) in ours.indexed) {
          for (final (a, b) in [
            (box.left, theirs[i].left),
            (box.top, theirs[i].top),
            (box.right, theirs[i].right),
            (box.bottom, theirs[i].bottom),
          ]) {
            if ((a - b).abs() > most) most = (a - b).abs();
          }
        }
        expect(most, lessThan(.01), reason: '$direction');
      }
    },
  );
}

class _Stretches extends ScrollBehavior {
  const _Stretches({required this.ours});

  final bool ours;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => ours
      ? const FrostedScrollBehavior(thumb: Color(0xFF000000))
            .buildOverscrollIndicator(context, child, details)
      : StretchingOverscrollIndicator(
          axisDirection: details.direction,
          child: child,
        );

  @override
  bool shouldNotify(_Stretches old) => old.ours != ours;
}
