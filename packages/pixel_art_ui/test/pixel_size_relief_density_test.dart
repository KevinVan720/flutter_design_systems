// The size of a pixel, how far the parts stand out, and the room in a control.
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

const _shot = ValueKey('shot');

Widget _app(PixelThemeData theme, Widget child) => PixelApp(
  theme: theme,
  darkTheme: theme,
  home: Center(
    child: RepaintBoundary(
      key: _shot,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(width: 340, child: child),
      ),
    ),
  ),
);

Future<Uint8List> _picture(
  WidgetTester tester,
  PixelThemeData theme,
  Widget child,
) async {
  await tester.pumpWidget(_app(theme, child));
  await tester.pumpAndSettle();
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final bytes = await tester.runAsync(() async {
    final image = await box.toImage(pixelRatio: tester.view.devicePixelRatio);
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return bytes!;
}

void _nothing() {}

/// The parts tried, each with its own style, and the theme with that style
/// for its kind.
final _parts =
    <
      String,
      (
        Widget Function(PixelStyle? style),
        PixelThemeData Function(PixelThemeData theme, PixelStyle style),
      )
    >{
      'button': (
        (s) => PixelButton(
          style: s,
          onPressed: _nothing,
          child: const Text('Save'),
        ),
        (t, s) => t.copyWith(buttonStyle: s),
      ),
      'icon button': (
        (s) => Center(
          child: PixelIconButton(
            style: s,
            onPressed: _nothing,
            semanticLabel: 'Search',
            icon: const PixelIcon(PixelIcons.search),
          ),
        ),
        (t, s) => t.copyWith(iconButtonStyle: s),
      ),
      'text field': (
        (s) => PixelTextField(style: s, hintText: 'Name'),
        (t, s) => t.copyWith(textFieldStyle: s),
      ),
      'checkbox': (
        (s) => PixelCheckbox(
          style: s,
          value: true,
          onChanged: (_) {},
          label: const Text('Post'),
        ),
        (t, s) => t.copyWith(checkboxStyle: s),
      ),
      'switch': (
        (s) => PixelSwitch(
          style: s,
          value: true,
          onChanged: (_) {},
          semanticLabel: 'Sound',
        ),
        (t, s) => t.copyWith(switchStyle: s),
      ),
      'slider': (
        (s) => PixelSlider(
          style: s,
          value: 0.4,
          onChanged: (_) {},
          semanticLabel: 'Volume',
        ),
        (t, s) => t.copyWith(sliderStyle: s),
      ),
      'tab bar': (
        (s) => PixelTabBar(
          style: s,
          selectedIndex: 0,
          onChanged: (_) {},
          tabs: const [
            PixelTab(label: Text('One')),
            PixelTab(label: Text('Two')),
          ],
        ),
        (t, s) => t.copyWith(tabStyle: s),
      ),
      'card': (
        (s) => PixelCard(style: s, child: const Text('A note')),
        (t, s) => t.copyWith(cardStyle: s),
      ),
    };

void main() {
  const flat = PixelRelief(band: 0, bevels: false, light: false, drop: 0);

  for (final size in [1.5, 2.0, 3.0, 4.0]) {
    for (final dpr in [1.0, 2.0, 2.625, 3.0]) {
      testWidgets('every part is whole pixels of $size at $dpr', (
        tester,
      ) async {
        setView(tester, dpr);
        final theme = PixelThemeData(pixelSize: size);
        for (final MapEntry(key: name, value: (build, _)) in _parts.entries) {
          await tester.pumpWidget(_app(theme, build(null)));
          await tester.pumpAndSettle();
          final paints = find.byType(PixelPaint);
          expect(paints, findsWidgets);
          for (final element in paints.evaluate()) {
            final unit = PixelGrid.of(element).unit;
            expect(unit * dpr, moreOrLessEquals((unit * dpr).roundToDouble()));
            final box = (element.renderObject! as RenderBox).size;
            // A part that fills its room may end inside a pixel; a part's
            // height is its own.
            final cells = box.height / unit;
            expect(
              (cells - cells.round()).abs(),
              lessThan(1e-6),
              reason: '$name: ${box.height} is not whole pixels of $unit',
            );
          }
        }
      });
    }
  }

  testWidgets('a calendar shows every weekday at the largest pixel', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        PixelThemeData.light().copyWith(pixelSize: 4),
        PixelCalendar(
          selectedDate: DateTime(2026, 11, 12),
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          onDateChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final name in ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']) {
      final line = tester.renderObject<RenderParagraph>(
        find.descendant(of: find.text(name), matching: find.byType(RichText)),
      );
      expect(line.didExceedMaxLines, isFalse, reason: name);
    }
  });

  testWidgets('a larger pixel makes a control larger, words and all', (
    tester,
  ) async {
    setView(tester, 2);
    final (build, _) = _parts['button']!;
    Future<Size> sizeAt(double pixel) async {
      await tester.pumpWidget(
        _app(PixelThemeData(pixelSize: pixel), Center(child: build(null))),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(PixelPaint).first);
    }

    final two = await sizeAt(2);
    expect(await sizeAt(3), two * 1.5);
    expect(await sizeAt(4), two * 2);
  });

  group('relief', () {
    for (final MapEntry(key: name, value: (build, kind)) in _parts.entries) {
      testWidgets('$name: the app, its kind and its own style agree', (
        tester,
      ) async {
        setView(tester, 2);
        final theme = PixelThemeData.light();
        final asItIs = await _picture(tester, theme, build(null));
        final app = await _picture(
          tester,
          theme.copyWith(relief: flat),
          build(null),
        );
        expect(app, isNot(equals(asItIs)), reason: 'the app');
        expect(
          await _picture(tester, kind(theme, flat.asStyle()), build(null)),
          equals(app),
          reason: 'its kind',
        );
        expect(
          await _picture(tester, theme, build(flat.asStyle())),
          equals(app),
          reason: 'its own',
        );
        // The nearest wins.
        expect(
          await _picture(
            tester,
            theme.copyWith(relief: flat),
            build(const PixelRelief().asStyle()),
          ),
          equals(asItIs),
          reason: 'back to full',
        );
      });
    }

    testWidgets('each piece is on its own', (tester) async {
      setView(tester, 2);
      final theme = PixelThemeData.light();
      final (button, _) = _parts['button']!;
      final (card, _) = _parts['card']!;
      Future<Uint8List> of(PixelRelief relief, Widget part) =>
          _picture(tester, theme.copyWith(relief: relief), part);
      Future<double> height(int band) async {
        await of(PixelRelief(band: band), Center(child: button(null)));
        return tester.getSize(find.byType(PixelPaint).first).height;
      }

      expect(await height(4) - await height(2), 4);
      expect(await height(2) - await height(0), 4);
      final full = await of(const PixelRelief(), button(null));
      expect(
        await of(const PixelRelief(bevels: false), button(null)),
        isNot(equals(full)),
      );
      // A button has no window's light and no drop.
      expect(
        await of(const PixelRelief(light: false, drop: 0), button(null)),
        equals(full),
      );
      final window = await of(const PixelRelief(), card(null));
      expect(
        await of(const PixelRelief(light: false), card(null)),
        isNot(equals(window)),
      );
      expect(
        await of(const PixelRelief(drop: 5), card(null)),
        isNot(equals(window)),
      );
      expect(await of(const PixelRelief(band: 5), card(null)), equals(window));
    });

    testWidgets('the named strengths are reliefs', (tester) async {
      setView(tester, 2);
      const same = {
        PixelEffects.full: PixelRelief(),
        PixelEffects.quiet: PixelRelief(light: false, drop: 0),
        PixelEffects.plain: flat,
      };
      for (final MapEntry(key: named, value: pieces) in same.entries) {
        for (final (build, _) in _parts.values) {
          expect(
            await _picture(
              tester,
              PixelThemeData.light(effects: named),
              build(null),
            ),
            equals(
              await _picture(
                tester,
                PixelThemeData(relief: pieces),
                build(null),
              ),
            ),
          );
        }
      }
    });

    test('new effects set the relief, unless it comes with them', () {
      final own = PixelThemeData(relief: const PixelRelief(band: 3));
      expect(own.copyWith().relief, const PixelRelief(band: 3));
      expect(
        own.copyWith(effects: PixelEffects.plain).relief,
        PixelEffects.plain,
      );
      expect(
        own.copyWith(effects: PixelEffects.plain, relief: flat).relief,
        flat,
      );
      expect(PixelThemeData.light().relief, PixelEffects.full);
    });
  });

  group('density', () {
    Future<Size> sizeOf(
      WidgetTester tester,
      PixelDensity density,
      Widget part, {
      double pixel = 2,
    }) async {
      await tester.pumpWidget(
        _app(
          PixelThemeData(density: density, pixelSize: pixel),
          Center(child: part),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(PixelPaint).first);
    }

    const roomy = PixelDensity(horizontal: 3, vertical: 2);

    testWidgets('a step is a pixel more on every side', (tester) async {
      setView(tester, 2);
      final (button, _) = _parts['button']!;
      for (final pixel in [2.0, 3.0]) {
        final now = await sizeOf(
          tester,
          PixelDensity.standard,
          button(null),
          pixel: pixel,
        );
        final more = await sizeOf(tester, roomy, button(null), pixel: pixel);
        expect(more.width - now.width, 6 * pixel);
        expect(more.height - now.height, 4 * pixel);
        final less = await sizeOf(
          tester,
          PixelDensity.comfortable,
          button(null),
          pixel: pixel,
        );
        expect(now.height - less.height, 2 * pixel);
      }
    });

    testWidgets('a key and a field beside a button stay as high as it', (
      tester,
    ) async {
      setView(tester, 2);
      for (final name in ['icon button', 'text field']) {
        final (build, _) = _parts[name]!;
        final now = await sizeOf(tester, PixelDensity.standard, build(null));
        final more = await sizeOf(tester, roomy, build(null));
        expect(more.height - now.height, 8, reason: name);
      }
    });

    testWidgets("a style's own padding is taken as it is", (tester) async {
      setView(tester, 2);
      final (button, _) = _parts['button']!;
      const own = PixelStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.all(12)),
      );
      expect(
        await sizeOf(tester, roomy, button(own)),
        await sizeOf(tester, PixelDensity.standard, button(own)),
      );
    });
  });

  testWidgets('marked words read in the dark', (tester) async {
    final theme = PixelThemeData.dark();
    await tester.pumpWidget(_app(theme, const PixelTextField(autofocus: true)));
    await tester.pump();
    final field = tester.widget<EditableText>(find.byType(EditableText));
    final a = field.style.color!.computeLuminance();
    final b = field.selectionColor!.computeLuminance();
    final contrast = a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
    expect(contrast, greaterThanOrEqualTo(4.5));
  });

  test('the words on a status colour of the app read on it', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
    }

    for (final brightness in Brightness.values) {
      for (final status in const [Color(0xFF1F4D1F), Color(0xFFC8D67A)]) {
        final c = PixelColors.from(
          brightness: brightness,
          fill: const Color(0xFF0F380F),
          background: const Color(0xFF9BBC0F),
          surface: const Color(0xFFC8D67A),
          text: const Color(0xFF0F380F),
          danger: status,
          success: status,
          warning: status,
          info: status,
        );
        for (final r in [c.danger, c.success, c.warning, c.info]) {
          expect(contrast(r.onFace, r.face), greaterThan(4.0));
        }
      }
    }
    // Pixel's own keep the words they have.
    expect(PixelColors.light().warning.onFace, const Color(0xFF2A1404));
    expect(PixelColors.light().danger.onFace, const Color(0xFFFFFFFF));
    expect(PixelColors.dark().danger.onFace, const Color(0xFF0A0A14));
  });
}
