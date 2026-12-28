// What every part owes someone who uses it with the keyboard alone, asks for
// less motion.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

import 'every_part.dart';

const _window = Size(420, 900);

Future<void> _show(
  WidgetTester tester,
  Widget part, {
  WeThemeData? theme,
  bool still = false,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = _window;
  addTearDown(tester.view.reset);
  final data = theme ?? WeThemeData.dark();
  await tester.pumpWidget(
    WeApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      theme: data,
      darkTheme: data,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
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
  setUpAll(weLoadFonts);

  for (final MapEntry(key: name, value: build) in everyPart.entries) {
    testWidgets('the $name shows where the keyboard is', (tester) async {
      for (final data in [WeThemeData.dark(), WeThemeData.light()]) {
        await _show(tester, build(), theme: data);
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
            _changed(before, now, focus.rect.inflate(20)),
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
  }

  for (final MapEntry(key: name, value: open) in everyOpened.entries) {
    Widget button() => Builder(
      builder: (context) => WeButton(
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
          _changed(before, now, focus.rect.inflate(20)),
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
  }
}
