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

  group('RawNumberField', () {
    late StateSetter update;
    double? value;
    Future<void> show(
      WidgetTester tester, {
      double step = 1,
      int? fractionDigits,
      double? Function(double? next)? takes,
    }) => tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return RawNumberField(
              value: value,
              step: step,
              fractionDigits: fractionDigits,
              onChanged: (next) =>
                  setState(() => value = takes == null ? next : takes(next)),
              fieldBuilder: (_, field) => plainField(
                controller: field.controller,
                focusNode: field.focusNode,
              ),
              buttonBuilder: (_, _) => const SizedBox.square(dimension: 48),
            );
          },
        ),
      ),
    );

    testWidgets('shows every decimal it keeps', (tester) async {
      for (final (number, digits, text) in [
        (1.2346, 4, '1.2346'),
        (1.5, 4, '1.5'),
        (2.0, 4, '2'),
        (1.23456, 4, '1.2346'),
        (0.12345678, 8, '0.12345678'),
        (1234.5, 2, '1,234.5'),
        (1.75, 0, '2'),
      ]) {
        value = number;
        await tester.pumpWidget(const SizedBox());
        await show(tester, fractionDigits: digits);
        expect(_text(tester), text, reason: '$number in $digits');
      }
    });

    testWidgets('a number too large for its step does not throw', (
      tester,
    ) async {
      value = 1;
      await show(tester, step: 0.01);
      await tester.enterText(find.byType(EditableText), '123456789012345');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(value, greaterThanOrEqualTo(123456789012345));
    });

    testWidgets('shows what the app makes of it while it has the focus', (
      tester,
    ) async {
      value = 5;
      await show(tester, takes: (next) => next! > 6 ? 6 : next);
      await tester.showKeyboard(find.byType(EditableText));
      update(() => value = 3);
      await tester.pump();
      expect(_text(tester), '3');
      // Clamped by the app.
      for (var i = 0; i < 5; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
      }
      expect(_text(tester), '6');
      // Text the reader is changing stays theirs.
      await tester.enterText(find.byType(EditableText), '4');
      update(() => value = 1);
      await tester.pump();
      expect(_text(tester), '4');
    });

    testWidgets('going to another window takes no half typed number', (
      tester,
    ) async {
      value = 5;
      await show(tester);
      await tester.enterText(find.byType(EditableText), '1');
      await _lookAway(tester);
      expect(value, 5);
      await tester.enterText(find.byType(EditableText), '12');
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pump();
      await tester.pump();
      expect(value, 12);
    }, variant: TargetPlatformVariant.desktop());
  });

  group('RawCombobox', () {
    Widget field(RawComboboxField field) =>
        plainField(controller: field.controller, focusNode: field.focusNode);

    testWidgets('searches once for the same words', (tester) async {
      final searched = <String>[];
      await tester.pumpWidget(
        harness(
          RawCombobox<String>(
            search: (query) async {
              searched.add(query);
              await Future<void>.delayed(const Duration(milliseconds: 100));
              return ['\u{306B}\u{307B}\u{3093}'];
            },
            fieldBuilder: (_, details) => field(details),
            optionBuilder: (_, option, _) => Text('option $option'),
          ),
        ),
      );
      await tester.showKeyboard(find.byType(EditableText));
      await tester.pumpAndSettle();
      searched.clear();
      // An input method ends the word while the search is under way, then the
      // caret moves.
      for (final value in const [
        TextEditingValue(
          text: '\u{306B}',
          selection: TextSelection.collapsed(offset: 1),
          composing: TextRange(start: 0, end: 1),
        ),
        TextEditingValue(
          text: '\u{306B}',
          selection: TextSelection.collapsed(offset: 1),
        ),
        TextEditingValue(
          text: '\u{306B}',
          selection: TextSelection.collapsed(offset: 0),
        ),
      ]) {
        tester.testTextInput.updateEditingValue(value);
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pumpAndSettle();
      expect(searched, ['\u{306B}']);
      expect(find.textContaining('option'), findsOne);
    });

    testWidgets('requireSelection: going to another window keeps the words', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          RawCombobox<String>(
            options: const ['Bergen', 'Berlin'],
            requireSelection: true,
            fieldBuilder: (_, details) => field(details),
            optionBuilder: (_, option, _) => Text(option),
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'Ber');
      await tester.pumpAndSettle();
      await _lookAway(tester);
      expect(_text(tester), 'Ber');
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      expect(_text(tester), isEmpty);
    }, variant: TargetPlatformVariant.desktop());
  });

  group('RawTagInput', () {
    Widget tags({
      required List<String> values,
      required ValueChanged<List<String>>? onChanged,
      List<String> options = const [],
    }) => harness(
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          child: RawTagInput<String>(
            values: values,
            onChanged: onChanged,
            options: options,
            onCreate: (text) => text,
            fieldBuilder: (_, field) => plainField(
              controller: field.controller,
              focusNode: field.focusNode,
            ),
            optionBuilder: (_, option, _) =>
                SizedBox(height: 48, child: Text('option $option')),
            tagBuilder: (_, value, _) => Text('tag $value'),
          ),
        ),
      ),
    );

    testWidgets('a picked name with a comma is one tag', (tester) async {
      final told = <List<String>>[];
      await tester.pumpWidget(
        tags(
          values: const [],
          onChanged: told.add,
          options: const ['Chen, Mara', 'Li, An'],
        ),
      );
      await tester.showKeyboard(find.byType(EditableText));
      await tester.pumpAndSettle();
      await tester.tap(find.text('option Chen, Mara'));
      await tester.pumpAndSettle();
      expect(told, [
        ['Chen, Mara'],
      ]);
      expect(_text(tester), isEmpty);
      // Typed names still part at a comma.
      await tester.enterText(find.byType(EditableText), 'Ann, Ben,');
      expect(told.last, ['Ann', 'Ben']);
    });

    testWidgets('disabled, it offers no removing', (tester) async {
      final handle = tester.ensureSemantics();
      for (final enabled in [true, false]) {
        await tester.pumpWidget(
          tags(
            values: const ['Ann', 'Ben'],
            onChanged: enabled ? (_) {} : null,
          ),
        );
        final data = tester
            .getSemantics(find.text('tag Ann'))
            .getSemanticsData();
        expect(
          data.customSemanticsActionIds ?? const <int>[],
          enabled ? hasLength(1) : isEmpty,
        );
        expect(
          data.hasAction(SemanticsAction.focus),
          enabled && defaultTargetPlatform != TargetPlatform.iOS,
        );
      }
      handle.dispose();
    });
  });

  testWidgets('RawInputDecorator: controls can come in beside a list while a '
      'screen reader is on', (tester) async {
    final handle = tester.ensureSemantics();
    late StateSetter update;
    var hasButtons = false;
    await tester.pumpWidget(
      harness(
        Center(
          child: SizedBox(
            width: 300,
            child: RawInputDecorator(
              labelText: 'Photos',
              builder: (_, parts) => parts.control,
              child: StatefulBuilder(
                builder: (context, setState) {
                  update = setState;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 40,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (var i = 0; i < 12; i++)
                              SizedBox(width: 60, child: Text('Photo $i')),
                          ],
                        ),
                      ),
                      if (hasButtons)
                        for (final name in ['Undo', 'Send'])
                          RawButton(
                            onPressed: () {},
                            builder: (_, _, child) => child!,
                            child: Text(name),
                          ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    for (final on in [true, false, true]) {
      update(() => hasButtons = on);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    expect(find.bySemanticsLabel('Undo'), findsOne);
    handle.dispose();
  });
}
