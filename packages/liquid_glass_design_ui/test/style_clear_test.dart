import 'dart:async' show unawaited;
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;

import 'scene.dart';

// Soap bubble is thin and clear: whatever carries words, a button, a bar, a sheet or a menu, lets through at least what Default does, and
// nothing in it shows as a plate that ends inside its rim.
void main() {
  SceneBinding.instance;
  const size = Size(402, 874);
  const icon = SizedBox.square(
    dimension: 22,
    child: ColoredBox(color: Color(0xFF606060)),
  );

  // What lies on the page, each by itself in the middle, and what opens over it.
  final parts = <(String, Widget Function(Widget page))>[
    for (final (name, part) in <(String, Widget)>[
      ('a button', GlassButton(onPressed: () {}, child: const Text('Share'))),
      (
        'a red button',
        GlassButton(
          onPressed: () {},
          tint: const Color(0xFFFF383C),
          child: const Text('Stop'),
        ),
      ),
      (
        'a group',
        GlassButtonGroup(
          items: [
            GlassBarItem(label: const Text('Edit'), onPressed: () {}),
            GlassBarItem(icon: icon, onPressed: () {}),
          ],
        ),
      ),
      ('a field', const SizedBox(width: 340, child: GlassSearchField())),
      (
        'a strip',
        GlassTabBar.strip(
          index: 0,
          onChanged: (_) {},
          tabs: const [
            GlassTab(label: 'Day'),
            GlassTab(label: 'Week'),
          ],
        ),
      ),
      (
        'a tab bar',
        SizedBox(
          width: 360,
          child: GlassTabBar(
            index: 0,
            onChanged: (_) {},
            tabs: const [
              GlassTab(label: 'Today', icon: icon),
              GlassTab(label: 'Tasks', icon: icon),
              GlassTab(label: 'Time', icon: icon),
            ],
          ),
        ),
      ),
      (
        'a pane',
        const Glass(
          shape: GlassShape.rounded(24),
          child: SizedBox(
            width: 300,
            height: 160,
            child: Center(child: Text('Words')),
          ),
        ),
      ),
    ])
      (
        name,
        (page) => Stack(
          children: [
            Positioned.fill(child: page),
            Center(child: part),
          ],
        ),
      ),
    (
      'a sheet',
      (page) => GlassSheet(
        open: true,
        heights: const [.5, 1],
        content: (_) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Timer'),
              const SizedBox(height: 120),
              const DefaultGlassTextTone(
                tone: GlassTextTone.secondary,
                child: Text('Since 8:18'),
              ),
              GlassButton(onPressed: () {}, child: const Text('Switch')),
            ],
          ),
        ),
        child: page,
      ),
    ),
    (
      'a popover',
      (page) => Stack(
        children: [
          Positioned.fill(child: page),
          Align(
            alignment: const Alignment(0, -.6),
            child: GlassPopover(
              open: true,
              content: (_) => const Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Share'),
                    SizedBox(height: 90),
                    DefaultGlassTextTone(
                      tone: GlassTextTone.secondary,
                      child: Text('Two see it'),
                    ),
                  ],
                ),
              ),
              child: const SizedBox.square(dimension: 44),
            ),
          ),
        ],
      ),
    ),
    (
      'a menu',
      (page) => Stack(
        children: [
          Positioned.fill(child: page),
          Align(
            alignment: const Alignment(0, -.6),
            child: GlassMenuPicker<String>(
              value: 'Time',
              options: const ['Today', 'Time', 'Settings'],
              onChanged: (_) {},
              glass: true,
            ),
          ),
        ],
      ),
    ),
    (
      'an alert',
      (page) => Navigator(
        onGenerateRoute: (settings) => PageRouteBuilder<void>(
          settings: settings,
          pageBuilder: (_, _, _) => page,
        ),
      ),
    ),
  ];

  for (final brightness in Brightness.values) {
    for (final (name, part) in parts) {
      // The screen with the part on it in [style], and the glass on it, the last of it on top.
      Future<(Seen, List<Rect>)> show(
        WidgetTester t,
        GlassStyle style,
        Widget page,
      ) async {
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 1));
        await t.pumpWidget(
          stage(
            KeyedSubtree(
              key: UniqueKey(),
              child: DefaultTextStyle(
                style: TextStyle(
                  color: brightness == Brightness.dark
                      ? const Color(0xFFFFFFFF)
                      : const Color(0xFF000000),
                ),
                child: Overlay.wrap(child: part(page)),
              ),
            ),
            style: style,
            brightness: brightness,
            size: size,
          ),
        );
        await t.pumpAndSettle();
        if (name == 'a menu') {
          await t.tap(find.byType(GlassMenuPicker<String>));
        }
        if (name == 'an alert') {
          unawaited(
            showGlassAlert(
              t.element(find.byWidget(page)),
              title: 'Unsaved',
              message: 'Save your changes?',
              actions: [
                GlassAlertAction(label: 'Save', onPressed: () {}),
                GlassAlertAction(
                  label: 'Cancel',
                  cancel: true,
                  onPressed: () {},
                ),
              ],
            ),
          );
        }
        await t.pumpAndSettle();
        final seen = await see(t, const Duration(milliseconds: 300));
        return (
          seen,
          [
            for (final e in find.byType(GlassPane).evaluate())
              if (e.renderObject case final RenderBox box when box.hasSize)
                MatrixUtils.transformRect(
                  box.getTransformTo(null),
                  Offset.zero & box.size,
                ).intersect(Offset.zero & size),
          ],
        );
      }

      testWidgets(
        '${brightness.name}: $name on Soap bubble is over an even page as on Default, from rim to rim',
        (t) async {
          await ready(t, size: size);
          for (final colour in const [
            Color(0xFFFFFFFF),
            Color(0xFF6BAEF5),
            Color(0xFF000000),
          ]) {
            final page = ColoredBox(
              color: colour,
              child: const SizedBox.expand(),
            );
            final (apple, panes) = await show(t, GlassStyle.standard, page);
            final (soap, _) = await show(t, GlassStyle.soapBubble, page);
            expect(panes, isNotEmpty);
            for (final pane in panes) {
              final in2 = pane.deflate(2);
              // Along its middle and a quarter down, all the way across, and down its middle.
              for (final p in [
                for (
                  var x = in2.left + in2.height / 2;
                  x < in2.right - in2.height / 2;
                  x++
                )
                  for (final y in [.25, .5, .75])
                    Offset(x, in2.top + in2.height * y),
                for (var x = in2.left; x < in2.right; x++)
                  Offset(x, in2.center.dy),
                for (var y = in2.top; y < in2.bottom; y++)
                  Offset(in2.center.dx, y),
              ]) {
                final a = apple.colour(p), b = soap.colour(p);
                final apart = [for (var i = 0; i < 3; i++) (a[i] - b[i]).abs()]
                    .reduce(math.max);
                expect(
                  apart,
                  lessThanOrEqualTo(6),
                  reason: '$name over $colour at $p of $pane: $a, $b',
                );
              }
            }
          }
        },
      );

      testWidgets(
        '${brightness.name}: $name on Soap bubble lets through of a busy page at least what Default does',
        (t) async {
          await ready(t, size: size);
          const page = CustomPaint(
            painter: _Stripes(),
            child: SizedBox.expand(),
          );
          final (apple, panes) = await show(t, GlassStyle.standard, page);
          final (soap, _) = await show(t, GlassStyle.soapBubble, page);
          // The largest, and how far apart the lightest and the darkest of it are, a little inside its lower edge, where no words are.
          final pane = panes.reduce(
            (a, b) => a.width * a.height > b.width * b.height ? a : b,
          );
          double through(Seen seen) {
            var lo = 255.0, hi = 0.0;
            final y = pane.bottom - math.min(pane.height * .2, 14);
            for (
              var x = pane.left + math.min(pane.height / 2, 30);
              x < pane.right - math.min(pane.height / 2, 30);
              x++
            ) {
              final v = seen.at(Offset(x, y));
              lo = math.min(lo, v);
              hi = math.max(hi, v);
            }
            return hi - lo;
          }

          final (a, b) = (through(apple), through(soap));
          expect(
            b,
            greaterThanOrEqualTo(a - 2),
            reason: 'Default $a, Soap bubble $b',
          );
        },
      );
    }
  }
}

// Upright stripes 24 points wide, black and white.
class _Stripes extends CustomPainter {
  const _Stripes();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    for (var x = 0.0; x < size.width; x += 48) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, 24, size.height),
        Paint()..color = const Color(0xFF000000),
      );
    }
  }

  @override
  bool shouldRepaint(_Stripes old) => false;
}
