# Split button: `BrutalSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`BrutalButton`](button.md) for an action without variants.
- [`BrutalMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`BrutalSplitButton(…)`

- `required VoidCallback? onPressed`: Saves the current draft.
- `required List<BrutalMenuItem> actions`: Supplies the alternate save action.
- `required Widget child`: The widget shown on the control.
- `bool filled = false`: Whether the halves are a screen's main action, in the signal colour.
- `String? menuLabel`: Names the control that opens the alternate action.

## Its pieces

`BrutalMenuItem(…)`

- `required Widget label`: The text.
- `required VoidCallback? onPressed`: What choosing it does; null disables it.
- `Widget? icon`: A glyph before the text.
- `bool? checked`: Whether it is the choice in force, in a menu, a context menu or a menu bar: its text bold with a square mark at the row's end, as a select's chosen item, and a screen reader says so.
- `String? shortcut`: The keys that run it, shown at the row's end as written (`⌘S`); see `activator`.
- `MenuSerializableShortcut? activator`: The shortcut that runs it, shown at the row's end in the platform's order and the reader's words when there is no `shortcut` (ui_core's `rawShortcutLabel`: `⌘S` on a Mac, `Ctrl+S` elsewhere).
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger colour.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      BrutalSplitButton(
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          BrutalMenuItem(
            label: Text('Save a copy'),
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
        child: const Text('Save'),
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}
```
