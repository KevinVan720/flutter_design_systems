# Chips: `StreamlineChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`StreamlineTag`](tag.md) for a label that only informs.
- [`StreamlineSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`StreamlineMultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`StreamlineChip(…)`

- `required String label`: The chip's words.
- `bool? selected`: Whether a filter chip is chosen: it latches down while on. Null for a chip that is not a choice.
- `ValueChanged<bool>? onSelected`: Receives the next value of a filter chip.
- `VoidCallback? onDeleted`: Shows a remove key; called when it is pressed.
- `Widget? icon`: A glyph before the label.
- `FocusNode? focusNode`: The focus node; null creates one.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineChip(
        label: 'Saved',
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
