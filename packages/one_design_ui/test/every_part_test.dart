// What every part owes someone who uses it with the keyboard alone, reads large
// text or from right to left, or asks for less motion or more contrast.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';
import 'support.dart';

const _strongLevels = DesignContrastLevels(
  words: 7,
  largeWords: 4.5,
  icons: 4.5,
  controls: 3,
);

void main() {
  for (final MapEntry(key: name, value: build) in everyPart.entries) {
    testWidgets('the $name builds everywhere', (tester) async {
      for (final theme in [OneThemeData.dark(), OneThemeData.light()]) {
        await show(tester, build(), theme: theme);
        expect(tester.takeException(), isNull, reason: '$name at rest');
      }
      for (final direction in TextDirection.values) {
        for (final width in const [402.0, 320.0]) {
          await show(
            tester,
            build(),
            scale: 2,
            size: Size(width, 874),
            direction: direction,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: '$name, $direction, large text in $width',
          );
        }
      }
      await clear(tester);
    });

    testWidgets('the $name shows where the keyboard is', (tester) async {
      await show(tester, build());
      var before = await seen(tester);
      final been = <FocusNode>{};
      for (var i = 0; i < 24; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await wait(tester);
        final focus = FocusManager.instance.primaryFocus!;
        if (focus is FocusScopeNode || !been.add(focus)) break;
        var now = await seen(tester);
        // The line stands a little way from the part.
        final place = focus.rect.inflate(16);
        var marks = changed(tester, before, now, place, least: 60);
        if (marks <= 12) {
          // A caret blinks.
          await wait(tester, 5);
          now = await seen(tester);
          marks = changed(tester, before, now, place, least: 60);
        }
        expect(
          marks,
          greaterThan(12),
          reason: '$name: stop ${been.length} at ${focus.rect}',
        );
        before = now;
      }
      await clear(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('the $name stands still under Reduce Motion', (tester) async {
      await show(tester, build(), still: true);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.binding.hasScheduledFrame, isFalse);
      await clear(tester);
    });

    testWidgets('the $name can be read with more contrast', (tester) async {
      for (final theme in [OneThemeData.dark(), OneThemeData.light()]) {
        await show(tester, build(), theme: theme, strong: true);
        final report = await tester.runDesignCheck(
          DesignContrastCheck(
            label: '$name, ${theme.colors.brightness.name}',
            failUnder: _strongLevels,
          ),
        );
        expect(report, hasNoDesignProblems);
      }
      await clear(tester);
    });
  }

  for (final MapEntry(key: name, value: open) in everyOpened.entries) {
    Widget button() => Builder(
      builder: (context) => OneButton(
        onPressed: () => open(context),
        child: const Text('Open it'),
      ),
    );

    testWidgets('the $name opens on every window and in large text', (
      tester,
    ) async {
      for (final size in const [
        Size(402, 874),
        Size(320, 568),
        Size(874, 402),
        Size(1440, 900),
      ]) {
        for (final scale in const [1.0, 2.0]) {
          await show(tester, button(), size: size, scale: scale);
          await tester.tap(find.text('Open it'));
          await wait(tester);
          expect(tester.takeException(), isNull, reason: '$name, $size');
        }
      }
      await clear(tester);
    });

    testWidgets('the $name is used by the keyboard', (tester) async {
      await show(tester, button());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final opener = FocusManager.instance.primaryFocus!;
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await wait(tester);
      final inside = <FocusNode>{};
      for (var i = 0; i < 8; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await wait(tester);
        final focus = FocusManager.instance.primaryFocus!;
        expect(focus, isNot(opener), reason: '$name: Tab left it');
        if (focus is FocusScopeNode || !inside.add(focus)) break;
      }
      expect(inside, isNotEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await wait(tester);
      expect(FocusManager.instance.primaryFocus, opener);
      await clear(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
