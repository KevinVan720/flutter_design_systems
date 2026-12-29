# Chips: `BacklitChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`BacklitTag`](tag.md) for a label that only informs.
- [`BacklitSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`BacklitTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`BacklitChip(…)`

- `required Widget label`: The chip's words.
- `bool selected = false`: Whether the chip is on: it glows.
- `ValueChanged<bool>? onSelected`: Receives the next value of a filter chip.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it takes a press.
- `FocusNode? focusNode`: Its focus; its own when null.
- `WidgetStatesController? statesController`: Its states, to read or to set.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitChip(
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
