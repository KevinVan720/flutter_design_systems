// What the keyboard or the pointer is on is marked, and nothing beside it.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawButton, RawTextField;

import 'support.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('the button of a time field, not the field', (tester) async {
    await show(
      tester,
      AntTimePicker(
        value: const AntTimeOfDay(hour: 9, minute: 30),
        onChanged: (_) {},
      ),
    );
    final box = tester.getRect(
      find
          .descendant(
            of: find.byType(AntTimePicker),
            matching: find.byType(AntSurface),
          )
          .first,
    );
    Future<Color> edge() => pixel(tester, box.centerLeft + const Offset(.5, 0));
    final still = await edge();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(await edge(), isNot(still), reason: 'the hour');
    while (find
        .ancestor(
          of: find.byElementPredicate(
            (element) => element == FocusManager.instance.primaryFocus?.context,
          ),
          matching: find.byType(RawButton),
        )
        .evaluate()
        .isEmpty) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(await edge(), still);
  });

  testWidgets('the box of a code under the pointer, not all of them', (
    tester,
  ) async {
    await show(tester, const AntOtp(length: 4));
    final boxes = find.descendant(
      of: find.byType(AntOtp),
      matching: find.byType(AntSurface),
    );
    Future<Color> edge(int i) => pixel(
      tester,
      tester.getRect(boxes.at(i)).centerLeft + const Offset(.5, 0),
    );
    final still = [for (var i = 0; i < 4; i++) await edge(i)];
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(boxes.at(1)));
    await tester.pumpAndSettle();
    expect(await edge(1), isNot(still[1]));
    for (final i in [0, 2, 3]) {
      expect(await edge(i), still[i], reason: 'box $i');
    }
    // Between two of them it is on neither.
    await mouse.moveTo(
      tester.getRect(boxes.at(1)).centerRight + const Offset(2, 0),
    );
    await tester.pumpAndSettle();
    expect(await edge(1), still[1]);
  });

  testWidgets('a palette leaves the room beside its rows over them, too', (
    tester,
  ) async {
    await show(
      tester,
      width: 520,
      AntCommandPalette(
        commands: [
          AntCommand(label: 'New note', onPressed: () {}),
          AntCommand(label: 'Open a folder', onPressed: () {}),
        ],
      ),
    );
    final row = tester.getRect(find.byType(RawButton).first);
    final search = tester.getRect(
      find
          .descendant(
            of: find.byType(RawTextField),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final panel = tester.getRect(find.byType(AntCommandPalette));
    expect(row.top - search.bottom, row.left - panel.left);
  });
}
