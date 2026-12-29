# Split button: `StudioSplitKey`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`StudioButton`](button.md) for an action without variants.
- [`StudioMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`StudioSplitKey(…)`

- `required Widget label`: Name of the primary action.
- `required VoidCallback? onPressed`: Saves the current draft.
- `required List<StudioMenuItem> actions`: Supplies the alternate save action.
- `bool lit = false`: Whether it is the screen's main action (graphite, lit).
- `String? menuLabel`: Names the control that opens the alternate action.

## Its pieces

`StudioMenuItem(…)`

- `required Widget label`: Its words: a `Text`, or your own widget.
- `required VoidCallback? onPressed`: What it does; null disables it.
- `Widget? icon`: A glyph before its text.
- `String? semanticLabel`: What a screen reader says and typing finds; null: the text of `label`.
- `bool? checked`: Whether it is the choice in force: a lamp at the row's end, lit where it is and dark where it is not, as in a select's list, and a screen reader says so.
- `String? shortcut`: The keys that do it too, printed at its end (`⌘ R`).
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger colour.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioSplitKey(
        label: Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          StudioMenuItem(
            label: Text('Save a copy'),
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}
```
