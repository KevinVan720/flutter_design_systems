# Chips: `StudioChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`StudioTag`](tag.md) for a label that only informs.
- [`StudioSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`StudioTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`StudioChip(…)`

- `required Widget label`: Condition applied by the chip.
- `bool selected = false`: Whether the saved-items filter is active.
- `ValueChanged<bool>? onSelected`: Updates the filter when the reader activates the chip.
- `VoidCallback? onDeleted`: Removes it; null for no cross.
- `Widget? icon`: A glyph before the legend.
- `bool enabled = true`: Whether it can be used.
- `String? deleteLabel`: The cross's name, before the chip's text ("Remove Interviews"); when null, the localized `RawWidgetsLocalizations.tagInputDeleteLabel` ("Remove").
- `FocusNode? focusNode`: The focus node; null creates one.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioChip(
        label: Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
