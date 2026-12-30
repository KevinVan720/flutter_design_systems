# Split button: `HologramSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`HologramButton`](button.md) for an action without variants.
- [`HologramMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`HologramSplitButton(…)`

- `required String label`: The main key's words.
- `required VoidCallback? onPressed`: The main key's press; null turns it off.
- `required List<RawSplitAction> actions`: The menu's commands: `HologramSplitAction`s, each with a label and a press.
- `Widget? icon`: The main key's glyph.
- `String? menuLabel`: What a screen reader calls the menu key.

`HologramSplitButton.primary(…)`: A button for the main action of a page, with a menu.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramSplitButton.primary(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          HologramSplitAction(
            label: 'Save a copy',
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
          HologramSplitAction(
            label: 'Save as template',
            onPressed: () => setState(() => result = 'Template saved'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}
```
