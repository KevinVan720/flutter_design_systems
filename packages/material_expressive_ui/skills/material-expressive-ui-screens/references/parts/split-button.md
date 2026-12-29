# Split button: `ExpressiveSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`ExpressiveFilledButton`](button.md) for an action without variants.
- [`ExpressiveMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`ExpressiveSplitButton(label, …)`

- `Widget label`: Name of the primary action.
- `required VoidCallback? onPressed`: Saves the current draft.
- `Widget? icon`: The leading button's icon, before the label.
- `ExpressiveSplitButtonKind kind = ExpressiveSplitButtonKind.filled`: The kind of both halves.
- `ExpressiveSplitButtonSize size = ExpressiveSplitButtonSize.small`: The size of both halves.
- `Widget Function(BuildContext, void Function())? menu`: Supplies the alternate save action.
- `bool? menuOpen`: Whether the menu is open, when the caller holds that state.
- `ValueChanged<bool>? onMenuOpenChanged`: Told when the trailing button opens or closes the menu.
- `String? menuLabel`: Names the control that opens the alternate action.
- `Widget trailingIcon = const Icon(ExpressiveSymbols.keyboardArrowDown)`: The trailing glyph: the chevron, turning a half turn when open.

## Its pieces

`ExpressiveMenuGroup(entries, …)`

- `List<ExpressiveMenuEntry> entries`: The group's items, in order.
- `Widget? label`: The group's label.

`ExpressiveMenuItem(label, …)`

- `Widget label`: The label.
- `VoidCallback? onPressed`: What a tap does, after the menu closes.
- `Widget? icon`: A leading glyph.
- `Widget? supportingText`: A second line under the label.
- `Widget? trailingText`: Trailing text: a keyboard shortcut (`MenuDefaults .DropdownMenuItemTrailingLabel`).
- `Widget? trailingIcon`: A trailing glyph (ignored when `trailingText` is set).
- `bool isDestructiveAction = false`: Whether it destroys something (Delete, Remove): in a standard menu its label and icons take the `error` role, as Compose's `MenuDefaults.itemColors(textColor = error)` sets a loss.

`ExpressiveMenuSurface(…)`

- `required List<ExpressiveMenuGroup> groups`: The groups, top to bottom.
- `bool vibrant = false`: Whether the menu wears the vibrant colours (a hero).

`ExpressiveSplitButtonKind`: `filled`, `tonal`, `outlined`, `elevated`

`ExpressiveSplitButtonSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveSplitButton(
        Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        menu: (context, close) => ExpressiveMenuSurface(
          groups: [
            ExpressiveMenuGroup([
              ExpressiveMenuItem(
                Text('Save a copy'),
                onPressed: () {
                  close();
                  setState(() => result = 'Copy saved');
                },
              ),
            ]),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}
```
