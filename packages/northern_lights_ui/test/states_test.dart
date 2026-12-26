// Every part under a pointer, a press and the keyboard's focus: it keeps its
// size, so that nothing round it moves, and nothing in it is cut off.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';

final GlobalKey _part = GlobalKey();

Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _show(
  WidgetTester tester,
  Widget part, {
  required Brightness brightness,
  required TextDirection direction,
  required double scale,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(420, 1400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    AuroraApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      brightness: brightness,
      builder: (context, page) => MediaQuery.withClampedTextScaling(
        minScaleFactor: scale,
        maxScaleFactor: scale,
        child: Directionality(textDirection: direction, child: page!),
      ),
      home: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [KeyedSubtree(key: _part, child: part)],
        ),
      ),
    ),
  );
  await _wait(tester);
}

void main() {
  setUpAll(auroraLoadFonts);
  setUp(() async {
    await TestWidgetsFlutterBinding.instance.runAsync(AuroraProgram.load);
  });

  for (final MapEntry(key: name, value: build) in everyPart.entries) {
    testWidgets('the $name keeps its size in every state', (tester) async {
      for (final (brightness, direction, scale) in const [
        (Brightness.dark, TextDirection.rtl, 2.0),
        (Brightness.light, TextDirection.ltr, 1.0),
      ]) {
        await _show(
          tester,
          build(),
          brightness: brightness,
          direction: direction,
          scale: scale,
        );
        final part = find.byKey(_part);
        final rest = tester.getSize(part);
        Future<void> holds(String state) async {
          final label = '$name, $state, ${brightness.name}, text $scale';
          expect(tester.takeException(), isNull, reason: label);
          expect(tester.getSize(part), rest, reason: label);
          expect(
            await tester.runDesignCheck(DesignOverflowCheck(label: label)),
            hasNoDesignProblems,
          );
        }

        await holds('at rest');
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _wait(tester);
        await holds('focused');
        final focus = FocusManager.instance.primaryFocus!;
        final place = focus is FocusScopeNode
            ? tester.getCenter(part)
            : focus.rect.center;
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(place);
        await _wait(tester);
        await holds('hovered');
        await mouse.down(place);
        await _wait(tester);
        await holds('pressed');
        await mouse.cancel();
        await mouse.removePointer();
        await _wait(tester);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
