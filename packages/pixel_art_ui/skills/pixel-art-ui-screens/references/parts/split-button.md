# Split button: `PixelSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`PixelButton`](button.md) for an action without variants.
- [`PixelMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`PixelSplitButton(…)`

- `required String label`: The main action's label.
- `required VoidCallback? onPressed`: The main action; null turns the main key off (the menu key stays).
- `required List<RawSplitAction> actions`: The menu's actions.
- `Widget? icon`: A glyph before the words: usually a `PixelIcon`.
- `String? menuLabel`: What a screen reader calls the menu key.

`PixelSplitButton.primary(…)`: The screen's main action, in the fill colour.

Used with it: [`PixelGapY`](page.md).

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          PixelSplitAction(
            label: 'Save a copy',
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
      ),
      const PixelGapY(6),
      Text(result),
    ],
  );
}
```
