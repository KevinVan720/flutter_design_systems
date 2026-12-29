# Split button: `MinimalSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`MinimalButton`](button.md) for an action without variants.
- [`MinimalMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`MinimalSplitButton(label, …)`

- `String label`: Name of the primary action.
- `required VoidCallback? onPressed`: Saves the current draft.
- `required List<MinimalMenuItem> actions`: Supplies the alternate save action.
- `MinimalButtonVariant variant = MinimalButtonVariant.primary`: The register, as a `MinimalButton`'s.
- `MinimalButtonSize size = MinimalButtonSize.medium`: The height, as a `MinimalButton`'s.
- `Widget? icon`: A glyph before the main action's words.
- `String? menuLabel`: Names the control that opens the alternate action.

## Its pieces

`MinimalButtonSize`: `small`, `medium`, `large`

`MinimalButtonVariant`: `primary`, `secondary`, `ghost`, `destructive`

`MinimalMenuItem(label, …)`

- `String label`: What it says: the text drawn, heard and found by a letter key.
- `Widget? labelWidget`: A widget drawn in `label`'s place (as Flutter's `DropdownMenuEntry.labelWidget`), in the item's type and colour; `label` stays what a screen reader hears and a letter key finds.
- `VoidCallback? onPressed`: What the item performs once the menu has closed; null disables it.
- `Widget? icon`: A glyph before the label.
- `bool selected = false`: The current choice of a menu that picks one: its text in the full text colour at medium weight and a check at the end, the other items muted.
- `bool isDestructiveAction = false`: The destructive register: the label and glyph in the destructive colour.
- `bool startsGroup = false`: Draw a hairline above this item, opening a new group.
- `MenuSerializableShortcut? shortcut`: The keys that perform it elsewhere, printed as key caps at the end in the platform's order and the reader's words (`⌘ D` on a Mac, `Ctrl D` elsewhere; ui_core's `rawShortcutKeys`): a hint, not a binding.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalSplitButton(
        'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          MinimalMenuItem(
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
