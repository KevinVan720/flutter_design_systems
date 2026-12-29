# Chips: `ComicChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`ComicTag`](tag.md) for a label that only informs.
- [`ComicSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`ComicMultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`ComicChip(label, …)`

- `Widget label`: Condition applied by the chip.
- `VoidCallback? onPressed`
- `bool selected = false`: Whether the saved-items filter is active.
- `VoidCallback? onDeleted`: Removes this chip through a separate control.
- `String? deleteButtonTooltipMessage`: Overrides the localized removal name; also shows a disabled remove control.
- `Widget? icon`: Optional mark before the label.
- `FocusNode? focusNode`: The caller's focus node for the chip's press, if any.
- `bool autofocus = false`: Whether the chip asks for the focus when it first appears.

`ComicChip.filter(…)`: Creates a filter chip: a choice the reader turns on and off, highlighted when `selected`. Also takes `required ValueChanged<bool>? onSelected`. Without `onPressed`, `onDeleted`, `deleteButtonTooltipMessage`.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:comic_ui/comic_ui.dart';

class FilterSaved extends StatefulWidget {
  const FilterSaved({super.key});
  @override
  State<FilterSaved> createState() => _FilterSavedState();
}

class _FilterSavedState extends State<FilterSaved> {
  bool savedOnly = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ComicChip.filter(
        Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
