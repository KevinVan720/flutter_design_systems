// A filled title bar in a colour of its own, on the window in use and on one behind it: the theme's highlight stays on
// the buttons, and the title reads on the bar whichever colour it is given.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

const _rose = Color(0xFF8E3B63), _pale = Color(0xFFE9C7D6);
const _slate = Color(0xFF4A5C6E);

Future<void> _show(
  WidgetTester tester,
  RetroDesktopTitleBar bar, {
  required bool active,
  Brightness brightness = Brightness.light,
}) async {
  await tester.pumpWidget(const SizedBox());
  final theme = RetroDesktopThemeData.classic(brightness)
      .copyWith(titleBar: bar);
  await tester.pumpWidget(
    RetroDesktopApp(
      theme: theme,
      darkTheme: theme,
      brightness: brightness,
      debugShowCheckedModeBanner: false,
      home: Padding(
        padding: const EdgeInsets.all(10),
        child: RetroDesktopWindowScope(
          active: active,
          compact: true,
          child: RetroDesktopWindow(
            title: const Text('Task details'),
            onClose: () {},
            child: const SizedBox(height: 100),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

RetroDesktopThemeData _theme(WidgetTester tester) =>
    RetroDesktopTheme.of(tester.element(find.text('Task details')));

// The colour the bar begins with, and the title's on it.
(Color, Color) _drawn(WidgetTester tester) {
  final window = find.byType(RetroDesktopWindow);
  final title = tester.widget<RichText>(
    find.descendant(
      of: window,
      matching: find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText() == 'Task details',
      ),
    ),
  );
  Color? fill;
  for (final e
      in find
          .descendant(
            of: window,
            matching: find.byWidgetPredicate(
              (w) => w is ColoredBox || w is DecoratedBox,
            ),
          )
          .evaluate()) {
    final box = tester.getRect(find.byWidget(e.widget));
    final words = tester.getRect(find.text('Task details'));
    if (box.top > words.top || box.bottom < words.bottom || box.height > 60) {
      continue;
    }
    fill ??= switch (e.widget) {
      ColoredBox(:final color) => color,
      DecoratedBox(
        decoration: BoxDecoration(gradient: final LinearGradient run?),
      ) =>
        run.colors.first,
      _ => null,
    };
  }
  return (fill!, title.text.style!.color!);
}

void main() {
  for (final finish in [
    RetroDesktopTitleFinish.band,
    RetroDesktopTitleFinish.gradient,
  ]) {
    for (final controls in RetroDesktopTitleControls.values) {
      testWidgets(
        '${finish.name} with ${controls.name} in colours of its own',
        (tester) async {
          final bar = RetroDesktopTitleBar(
            finish: finish,
            controls: controls,
            color: _rose,
            inactiveColor: _slate,
          );
          for (final brightness in Brightness.values) {
            await _show(tester, bar, active: true, brightness: brightness);
            var (fill, ink) = _drawn(tester);
            expect(fill, _rose);
            expect(RawPalette.contrastRatio(ink, fill), greaterThan(4.5));
            expect(_theme(tester).colors.highlight, isNot(_rose));

            await _show(tester, bar, active: false, brightness: brightness);
            (fill, ink) = _drawn(tester);
            expect(fill, _slate);
            expect(RawPalette.contrastRatio(ink, fill), greaterThan(4.5));
          }
        },
      );
    }
  }

  testWidgets(
    'a pale bar takes dark words, and words given are drawn as given',
    (tester) async {
      const bar = RetroDesktopTitleBar(
        finish: RetroDesktopTitleFinish.band,
        color: _pale,
      );
      await _show(tester, bar, active: true);
      final (fill, ink) = _drawn(tester);
      expect(fill, _pale);
      expect(ink, _theme(tester).colors.text);

      await _show(
        tester,
        bar.copyWith(
          textColor: _rose,
          inactiveTextColor: _slate,
          inactiveColor: _pale,
        ),
        active: true,
      );
      expect(_drawn(tester), (_pale, _rose));
      await _show(
        tester,
        bar.copyWith(
          textColor: _rose,
          inactiveTextColor: _slate,
          inactiveColor: _pale,
        ),
        active: false,
      );
      expect(_drawn(tester), (_pale, _slate));
    },
  );

  testWidgets('without them the bar is the highlight, and grey behind', (
    tester,
  ) async {
    await _show(tester, RetroDesktopTitleBar.chisel, active: true);
    final c = _theme(tester).colors;
    expect(_drawn(tester), (c.highlight, c.onHighlight));
    await _show(tester, RetroDesktopTitleBar.chisel, active: false);
    expect(_drawn(tester), (c.platinumDark, c.textTertiary));
  });
}
