// What every part owes someone who uses it with the keyboard alone, asks for
// less motion or for more contrast.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:spectrum_ui/src/theme/strong.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';
import 'support.dart';

const _window = Size(420, 900);

const _strongLevels = DesignContrastLevels(
  words: 7,
  largeWords: 4.5,
  icons: 4.5,
  controls: 3,
);

Future<void> _show(
  WidgetTester tester,
  Widget part, {
  SpectrumThemeData? theme,
  bool still = false,
  bool strong = false,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = _window;
  addTearDown(tester.view.reset);
  final data = theme ?? SpectrumThemeData.light();
  await tester.pumpWidget(
    SpectrumApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      theme: data,
      darkTheme: data,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: still, highContrast: strong),
        child: page!,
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
  setUpAll(spectrumLoadFonts);
  buildsEverywhere(everyPart);

  for (final MapEntry(key: name, value: build) in everyPart.entries) {
    testWidgets('the $name shows where the keyboard is', (tester) async {
      for (final data in [
        SpectrumThemeData.light(),
        SpectrumThemeData.dark(),
      ]) {
        await _show(tester, build(), theme: data);
        // A part that takes the focus as it opens shows it from the start.
        final opened = FocusManager.instance.primaryFocus;
        if (opened != null && opened is! FocusScopeNode) {
          opened.unfocus();
          await _wait(tester);
        }
        var before = await _seen(tester);
        final been = <FocusNode>{};
        for (var i = 0; i < 24; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await _wait(tester);
          final focus = FocusManager.instance.primaryFocus!;
          if (focus is FocusScopeNode || !been.add(focus)) break;
          final now = await _seen(tester);
          expect(
            // A field's line is a little way from its words.
            _changed(before, now, focus.rect.inflate(16)),
            greaterThan(12),
            reason:
                '$name: stop ${been.length} at ${focus.rect}, '
                '${data.colors.brightness.name}',
          );
          before = now;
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

    testWidgets('the $name can be read with more contrast', (tester) async {
      for (final theme in [
        SpectrumThemeData.light(),
        SpectrumThemeData.dark(),
      ]) {
        await _show(
          tester,
          build(),
          theme: spectrumStrong(theme),
          strong: true,
        );
        final report = await tester.runDesignCheck(
          DesignContrastCheck(
            label: '$name, ${theme.colors.brightness.name}',
            failUnder: _strongLevels,
          ),
        );
        expect(report, hasNoDesignProblems);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });
  }

  for (final MapEntry(key: name, value: open) in everyOpened.entries) {
    Widget button() => Builder(
      builder: (context) => SpectrumButton(
        onPressed: () => open(context),
        child: const Text('Open it'),
      ),
    );

    testWidgets('the $name is used by the keyboard', (tester) async {
      await _show(tester, button());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final opener = FocusManager.instance.primaryFocus!;
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _wait(tester);
      // Where it opens: a list of commands has no other stop than its field.
      final first = FocusManager.instance.primaryFocus!;
      final inside = <FocusNode>{};
      var before = await _seen(tester);
      for (var i = 0; i < 8; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _wait(tester);
        final focus = FocusManager.instance.primaryFocus!;
        expect(focus, isNot(opener), reason: '$name: Tab left it');
        if (focus is FocusScopeNode || !inside.add(focus)) break;
        if (focus == first) break;
        final now = await _seen(tester);
        expect(
          _changed(before, now, focus.rect.inflate(16)),
          greaterThan(12),
          reason: '$name: stop ${inside.length} at ${focus.rect}',
        );
        before = now;
      }
      expect(inside, isNotEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _wait(tester);
      expect(FocusManager.instance.primaryFocus, opener);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('the $name can be read with more contrast', (tester) async {
      for (final theme in [
        SpectrumThemeData.light(),
        SpectrumThemeData.dark(),
      ]) {
        await _show(
          tester,
          button(),
          theme: spectrumStrong(theme),
          strong: true,
        );
        await tester.tap(find.text('Open it'));
        await _wait(tester);
        final report = await tester.runDesignCheck(
          DesignContrastCheck(
            label: '$name, ${theme.colors.brightness.name}',
            failUnder: _strongLevels,
          ),
        );
        expect(report, hasNoDesignProblems);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });
  }
}
