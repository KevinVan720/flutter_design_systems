# ui_core_test

Checks for Flutter widget tests that find what is wrong in any design: a tap target smaller than it looks, a text field
without a name, text cut off, a label out of the middle. They read Material, Cupertino and your own widgets alike, and
each report names the control and what is wrong with it.

## Install

```sh
flutter pub add dev:ui_core_test
```

The first test below also needs `material_ui`: `flutter pub add material_ui`.

## A first test

Pump a screen, run a check on it and expect no problems:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets('the settings screen reads right', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              const TextField(
                decoration: InputDecoration(labelText: 'Display name'),
              ),
              SwitchListTile(
                title: const Text('Notifications'),
                value: true,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    for (final check in const <DesignCheck>[
      DesignCheckableCheck(),
      DesignTextFieldNameCheck(),
      DesignTapTargetCheck(),
      DesignCursorCheck(),
    ]) {
      expect(await tester.runDesignCheck(check), hasNoDesignProblems);
    }
  });
}
```

A test that fails lists each problem. To check only a part of the screen, give `at:` a finder:
`tester.runDesignCheck(check, at: find.byType(SettingsCard))`.

Checks that read pixels need the app's typefaces. Call `setUpAll(loadFontManifest)` first.

## Checks

| Group | What they find |
|---|---|
| Screen readers | a control that says it is something else, a text field without a name, two controls read as one, help and errors that are not read with their field |
| Taps and the mouse | tap targets that are too small or not where the control is, a missing click cursor |
| Keyboard | radio buttons without arrow keys, focus that hardly shows or is out of sight, a control that Tab doesn't leave, a field under the on-screen keyboard |
| Layout | overflow, labels out of the middle, words broken in two, text and controls cut off, open lists and dialogs that don't fit |
| Drawing | shadows cut flat, slow blurs, page dots that can't be seen |
| Colours | contrast, against the levels your test sets, and status colours that are too much alike |

Any of them can run over several variants of a screen, such as dark mode, larger text or right to left.

## Documentation

- [Every check](doc/checks.md): what it reads and how to run it, also as one of Flutter's accessibility guidelines.
- [Tests for a design system](doc/design_system.md): ready tests for its sheets, menus, fields and other widgets.
- [What a new version may change](doc/versions.md)
- [Example](example): a settings screen with its tests.
- [API reference](https://pub.dev/documentation/ui_core_test/latest/)

It needs Flutter 3.47.0 or later.

## Licence

BSD 3-Clause.
