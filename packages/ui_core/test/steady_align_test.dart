import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _panel = ValueKey('panel');

// A panel 400 wide in a window [size], with a keyboard [keyboard] high,
// placed as the command palette is.
Future<Rect> _place(
  WidgetTester tester,
  double height, {
  Size size = const Size(1440, 900),
  double keyboard = 0,
  AlignmentGeometry alignment = const Alignment(0, -0.6),
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size
    ..viewInsets = FakeViewPadding(bottom: keyboard);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(
      textDirection: direction,
      child: MediaQuery.fromView(
        view: tester.view,
        child: RawAboveKeyboard(
          child: RawSteadyAlign(
            alignment: alignment,
            child: SizedBox(key: _panel, width: 400, height: height),
          ),
        ),
      ),
    ),
  );
  return tester.getRect(find.byKey(_panel));
}

void main() {
  testWidgets('it opens where an Align puts it', (tester) async {
    for (final direction in TextDirection.values) {
      for (final alignment in const <AlignmentGeometry>[
        Alignment(0, -0.6),
        AlignmentDirectional.bottomStart,
        Alignment.center,
      ]) {
        for (final height in const [300.0, 1200.0]) {
          final placed = await _place(
            tester,
            height,
            alignment: alignment,
            direction: direction,
          );
          await tester.pumpWidget(
            Directionality(
              textDirection: direction,
              child: Align(
                alignment: alignment,
                child: SizedBox(key: _panel, width: 400, height: height),
              ),
            ),
          );
          expect(placed, tester.getRect(find.byKey(_panel)));
        }
      }
    }
  });

  testWidgets('its top stays as it gets shorter and longer', (tester) async {
    final opened = await _place(tester, 400);
    expect(opened.top, 100);
    expect(await _place(tester, 80), const Rect.fromLTWH(520, 100, 400, 80));
    expect(await _place(tester, 400), opened);
    // One that grows takes the room under its top.
    expect(await _place(tester, 600), const Rect.fromLTWH(520, 100, 400, 600));
    expect(await _place(tester, 2000), const Rect.fromLTRB(520, 100, 920, 900));
    expect(await _place(tester, 400), opened);
  });

  testWidgets('the keyboard gives it a new place, and its first one back', (
    tester,
  ) async {
    const phone = Size(402, 874);
    final opened = await _place(tester, 420, size: phone);
    expect(opened.top, closeTo((874 - 420) * 0.2, 0.01));
    // Squeezed: all the room over the keyboard.
    final squeezed = await _place(tester, 420, size: phone, keyboard: 474);
    expect(squeezed, const Rect.fromLTRB(1, 0, 401, 400));
    // Typed in: the field stays at the top.
    expect((await _place(tester, 90, size: phone, keyboard: 474)).top, 0);
    // The keyboard goes, the list still short: where it opened.
    expect((await _place(tester, 90, size: phone)).top, opened.top);
    expect(await _place(tester, 420, size: phone), opened);
  });

  testWidgets('a window resized over a full list places it as an Align', (
    tester,
  ) async {
    await _place(tester, 400);
    expect((await _place(tester, 440, size: const Size(700, 640))).top, 40);
    expect((await _place(tester, 400)).top, 100);
  });

  testWidgets("the command palette's field stays as its list empties", (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      harness(
        Builder(
          builder: (context) => GestureDetector(
            onTap: () => showRawCommandPalette(
              context: context,
              palette: (run) => RawCommandPalette(
                onSelected: run,
                commands: [
                  for (final name in const ['Profile', 'Projects', 'Quit'])
                    for (var i = 1; i <= 4; i++)
                      RawCommand(label: '$name $i', onPressed: () {}),
                ],
                fieldBuilder: (context, details) => SizedBox(
                  height: 48,
                  child: EditableText(
                    controller: details.controller,
                    focusNode: details.focusNode,
                    style: const TextStyle(fontSize: 14),
                    cursorColor: const Color(0xFF000000),
                    backgroundCursorColor: const Color(0xFF888888),
                  ),
                ),
                itemBuilder: (context, command, details) =>
                    SizedBox(height: 32, child: Text(command.label)),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    double top() => tester.getRect(find.byType(EditableText)).top;
    final opened = top();
    expect(find.text('Quit 1'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'pro');
    await tester.pumpAndSettle();
    expect(find.text('Quit 1'), findsNothing);
    expect(top(), opened);
    await tester.enterText(find.byType(EditableText), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('Profile 1'), findsNothing);
    expect(top(), opened);
  });
}
