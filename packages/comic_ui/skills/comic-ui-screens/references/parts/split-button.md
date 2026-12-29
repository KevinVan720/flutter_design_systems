# Split button: `ComicSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`ComicButton`](button.md) for an action without variants.
- [`ComicMenuAnchor`](menu.md) when no variant is wanted more than the others.

## How it is made

`ComicSplitButton(label, …)`

- `Widget label`: Name of the primary action.
- `required VoidCallback? onPressed`: Saves the current draft.
- `required List<ComicSplitAction> actions`: Supplies the alternate save action.
- `String? menuLabel`: Names the control that opens the alternate action.

## Its pieces

`ComicSplitAction(label, …)`

- `String label`: Its text: what a screen reader and type-ahead read, and what the menu shows unless `labelWidget` is given.
- `required VoidCallback? onPressed`: Called when chosen; null disables it.
- `Widget? labelWidget`: What the menu shows in place of `label`'s words; null: `label`.
- `Widget? leading`: A glyph before the text; null: none.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicSplitButton(
        Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          ComicSplitAction(
            'Save a copy',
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
