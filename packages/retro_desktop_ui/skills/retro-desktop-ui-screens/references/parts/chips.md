# Chips: `RetroDesktopChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`RetroDesktopTag`](tag.md) for a label that only informs.
- [`RetroDesktopSegmentedButton`](segmented-control.md) when exactly one is always on.

## How it is made

`RetroDesktopChip(label, …)`

- `Widget label`: Condition applied by the chip.
- `VoidCallback? onPressed`: Updates the filter when the reader activates the chip.
- `bool selected = false`: Whether the saved-items filter is active.
- `Widget? leading`: Stands right before the text, on their line: a tag's `#`.
- `Widget? icon`: The glyph shown with the content.
- `RetroDesktopButtonSize size = RetroDesktopButtonSize.medium`: The size of the visible surface; minimum interactive reach is retained.
- `bool isEnabled = true`: Whether the part accepts user interaction.
- `bool filter = false`: Whether the chip represents a filter choice.
- `VoidCallback? onDeleted`: Called when the chip's remove action is activated.
- `String? deleteLabel`: Overrides the accessible name of the remove action.
- `FocusNode? focusNode`
- `bool autofocus = false`

`RetroDesktopChip.outlined(…)`: Creates the chip that adds: no surface, a plain outline.

## Its pieces

`RetroDesktopButtonSize`: `small`, `medium`, `large`

Used with it: [`RetroDesktopSurface`](page.md).

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class FilterSaved extends StatefulWidget {
  const FilterSaved({super.key});
  @override
  State<FilterSaved> createState() => _FilterSavedState();
}

class _FilterSavedState extends State<FilterSaved> {
  bool savedOnly = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopChip(
          Text('Saved'),
          selected: savedOnly,
          onPressed: () => setState(() => savedOnly = !savedOnly),
        ),
        const SizedBox(height: 12),
        Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
      ],
    ),
  );
}
```
