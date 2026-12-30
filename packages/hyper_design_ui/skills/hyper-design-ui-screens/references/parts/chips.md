# Chips: `HyperChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`HyperTag`](tag.md) for a label that only informs.
- [`HyperSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`HyperTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`HyperChip(…)`

- `required Widget label`: The text on the chip.
- `bool selected = false`: Whether the chip is on. A chip that is on has the accent.
- `ValueChanged<bool>? onSelected`: Called with the new value when the chip is pressed.
- `Widget? icon`: An icon before the text.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: Its states, to read or to set.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperChip(
        label: const Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
