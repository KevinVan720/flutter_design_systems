# Chips: `LacquerChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`LacquerTag`](tag.md) for a label that only informs.
- [`LacquerSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`LacquerTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`LacquerChip(…)`

- `required Widget label`: Its text.
- `required bool selected`: Whether it is chosen.
- `required ValueChanged<bool>? onSelected`: Called with the next value; null turns it off.
- `Widget? icon`: An icon before the label.
- `FocusNode? focusNode`: The focus node; null creates one.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerChip(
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
