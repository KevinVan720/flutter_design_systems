// What is typed, pasted and picked in ui_core's fields: a one-time code, a
// number, a combobox's words, a tag.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

/// Sends the app to another window and back, as on a computer.
Future<void> _lookAway(WidgetTester tester) async {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
    await tester.pump();
  }
}

String _text(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).controller.text;

void main() {
  group('RawOtpField', () {
    testWidgets('a new code in place of a wrong one is complete too', (
      tester,
    ) async {
      final completed = <String>[];
      await tester.pumpWidget(
        harness(
          RawOtpField(
            length: 4,
            slotBuilder: (_, slot) => Text(slot.character),
            onCompleted: completed.add,
          ),
        ),
      );
      final field = find.byType(EditableText);
      await tester.enterText(field, '1234');
      await tester.enterText(field, '5678');
      expect(completed, ['1234', '5678']);
      // The same code again, whole once more.
      await tester.enterText(field, '567');
      await tester.enterText(field, '5678');
      expect(completed, ['1234', '5678', '5678']);
    });

    testWidgets('Paste in its menu, by a mouse', (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => switch (call.method) {
          'Clipboard.hasStrings' => {'value': true},
          'Clipboard.getData' => {'text': '1234'},
          _ => null,
        },
      );
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      String? code;
      await tester.pumpWidget(
        harness(
          Center(
            child: RawOtpField(
              length: 4,
              onChanged: (value) => code = value,
              slotBuilder: (_, slot) =>
                  SizedBox(width: 40, height: 48, child: Text(slot.character)),
              contextMenuBuilder: (_, _, items) => Align(
                alignment: Alignment.topLeft,
                child: GestureDetector(
                  onTap: items.single.onPressed,
                  child: const Text('Paste'),
                ),
              ),
            ),
          ),
        ),
      );
      Future<void> press(Finder at, int button) async {
        final mouse = await tester.startGesture(
          tester.getCenter(at),
          kind: PointerDeviceKind.mouse,
          buttons: button,
        );
        await tester.pump(const Duration(milliseconds: 80));
        await mouse.up();
        await mouse.removePointer();
        await tester.pumpAndSettle();
      }

      await press(find.byType(EditableText), kSecondaryMouseButton);
      await press(find.text('Paste'), kPrimaryMouseButton);
      expect(code, '1234');
    }, variant: TargetPlatformVariant.all());
  });
}
