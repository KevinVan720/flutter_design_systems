# Split button: `CyberdeckSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`CyberdeckButton`](button.md) for an action without variants.
- [`CyberdeckMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`CyberdeckSplitButton(…)`

- `required Widget label`: Primary action label.
- `required VoidCallback? onPressed`: Called when the primary half is pressed; null disables it.
- `required List<RawSplitAction> actions`: Secondary menu actions opened by the chevron half.
- `String? menuLabel`: Semantic label for the menu button.
- `String? semanticLabel`: What a screen reader says for the primary half: `label`'s words when null.
- `MenuController? controller`: Optional controller for opening/closing the menu programmatically.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart';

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
      CyberdeckSplitButton(
        label: Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          RawSplitAction(
            label: 'Save a copy',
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
