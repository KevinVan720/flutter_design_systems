// What every part owes someone who uses it with the keyboard alone, with large
// text, from right to left or with a screen reader, asks for less motion or for
// more contrast.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:backlit_ui/backlit_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';

const _window = Size(420, 900);

// What a part keeps at every size of screen and text, in either direction.
const _whole = <DesignCheck>[
  DesignOverflowCheck(),
  DesignWordBreakCheck(),
  DesignClipCheck(),
  DesignTapTargetCheck(),
  DesignControlNodesCheck(),
  DesignCheckableCheck(),
  DesignTextFieldNameCheck(),
  DesignFieldSemanticsCheck(),
  DesignTooltipNodeCheck(),
  DesignCursorCheck(),
];

Future<void> _show(
  WidgetTester tester,
  Widget part, {
  BacklitThemeData? theme,
  bool still = false,
  bool strong = false,
  Size window = _window,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = window;
  addTearDown(tester.view.reset);
  final data = theme ?? BacklitThemeData.dark();
  await tester.pumpWidget(
    BacklitApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      theme: data,
      darkTheme: data,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: still,
          highContrast: strong,
          textScaler: TextScaler.linear(scale),
        ),
        // The theme again, now that more contrast is asked for.
        child: BacklitTheme(
          data: data,
          child: Directionality(textDirection: direction, child: page!),
        ),
      ),
      home: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [part],
        ),
      ),
    ),
  );
  await _wait(tester);
}

Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<ByteData> _seen(WidgetTester tester) async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  return (await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & _window);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!;
  }))!;
}

// How many points in [place] look different in [a] and [b].
int _changed(ByteData a, ByteData b, Rect place) {
  final wide = _window.width.toInt();
  final box = place.intersect(Offset.zero & _window);
  var count = 0;
  for (var y = box.top.floor(); y < box.bottom.floor(); y++) {
    for (var x = box.left.floor(); x < box.right.floor(); x++) {
      final i = (y * wide + x) * 4;
      final way =
          (a.getUint8(i) - b.getUint8(i)).abs() +
          (a.getUint8(i + 1) - b.getUint8(i + 1)).abs() +
          (a.getUint8(i + 2) - b.getUint8(i + 2)).abs();
      if (way > 60) count++;
    }
  }
  return count;
}

void main() {
  setUpAll(backlitLoadFonts);
  setUp(() async {
    await TestWidgetsFlutterBinding.instance.runAsync(BacklitProgram.load);
  });

  for (final (name, part) in [
    ('checkbox', BacklitCheckbox(value: true, onChanged: (_) {})),
    ('switch', BacklitSwitch(value: true, onChanged: (_) {})),
    ('radio', BacklitRadio(value: 1, groupValue: 1, onChanged: (_) {})),
  ]) {
    testWidgets('a $name that is on looks different with the focus', (
      tester,
    ) async {
      for (final theme in [
        BacklitThemeData.dark(),
        BacklitThemeData.light(),
        BacklitThemeData.dark(effects: BacklitEffects.plain),
        BacklitThemeData.light(effects: BacklitEffects.plain),
      ]) {
        await _show(tester, part, theme: theme);
        final rest = await _seen(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _wait(tester);
        final focus = FocusManager.instance.primaryFocus!;
        expect(focus, isNot(isA<FocusScopeNode>()));
        expect(
          _changed(rest, await _seen(tester), focus.rect.inflate(8)),
          greaterThan(100),
          reason: 'dark: ${theme.colors.isDark}, light ${theme.effects.light}',
        );
      }
    });
  }

  for (final MapEntry(key: name, value: build) in everyPart.entries) {
    testWidgets('the $name shows where the keyboard is', (tester) async {
      for (final effects in [BacklitEffects.full, BacklitEffects.plain]) {
        await _show(
          tester,
          build(),
          theme: BacklitThemeData.dark(effects: effects),
        );
        final rest = await _seen(tester);
        final been = <FocusNode>{};
        for (var i = 0; i < 24; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await _wait(tester);
          final focus = FocusManager.instance.primaryFocus!;
          if (focus is FocusScopeNode || !been.add(focus)) break;
          expect(
            _changed(rest, await _seen(tester), focus.rect.inflate(16)),
            greaterThan(12),
            reason:
                '$name: stop ${been.length} at ${focus.rect}, '
                'light ${effects.light}',
          );
        }
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('the $name stands still under Reduce Motion', (tester) async {
      await _show(tester, build(), still: true);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the $name keeps whole at every size', (tester) async {
      final handle = tester.ensureSemantics();
      Future<void> check(String where) async {
        for (final check in _whole) {
          // A ruler's figures fade out at its ends.
          if (name == 'ruler' && check is DesignClipCheck) continue;
          // Only a slide's knob takes the pointer, in the slide's own node.
          if (name == 'slide to confirm' &&
              (check is DesignTapTargetCheck || check is DesignCursorCheck)) {
            continue;
          }
          final report = await tester.runDesignCheck(check);
          expect(report, hasNoDesignProblems, reason: '$name, $where');
        }
      }

      await _show(tester, build());
      await check('as it comes');
      await _show(tester, build(), window: const Size(344, 640), scale: 2);
      await check('text at 200 %');
      await _show(
        tester,
        build(),
        window: const Size(360, 780),
        scale: 1.5,
        direction: TextDirection.rtl,
        theme: BacklitThemeData.light(),
      );
      await check('right to left');
      handle.dispose();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('the $name can be read', (tester) async {
      for (final theme in [BacklitThemeData.dark(), BacklitThemeData.light()]) {
        await _show(tester, build(), theme: theme);
        final report = await tester.runDesignCheck(
          DesignContrastCheck(
            label: '$name, ${theme.colors.brightness.name}',
            failUnder: const DesignContrastLevels(
              words: 4.5,
              largeWords: 3,
              icons: 3,
              controls: 3,
            ),
          ),
        );
        expect(report, hasNoDesignProblems);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('the $name can be read with more contrast', (tester) async {
      for (final theme in [BacklitThemeData.dark(), BacklitThemeData.light()]) {
        await _show(tester, build(), theme: theme, strong: true);
        final report = await tester.runDesignCheck(
          DesignContrastCheck(
            label: '$name, ${theme.colors.brightness.name}',
            failUnder: const DesignContrastLevels(
              words: 7,
              largeWords: 4.5,
              icons: 4.5,
              controls: 3,
            ),
          ),
        );
        expect(report, hasNoDesignProblems);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });
  }
}
