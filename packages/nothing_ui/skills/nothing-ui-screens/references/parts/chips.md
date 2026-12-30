# Chips: `NothingChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`NothingTag`](tag.md) for a label that only informs.
- [`NothingSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`NothingTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`NothingChip(…)`

- `required Widget label`: The text on the chip.
- `String? count`: A small number after the text: how many things a filter finds.
- `bool selected = false`: Whether the chip is on. A chip that is on is filled.
- `ValueChanged<bool>? onSelected`: Called with the new value when the chip is pressed.
- `VoidCallback? onPressed`: Called when the chip is pressed, for a chip that does something instead of being on or off.
- `VoidCallback? onDeleted`: Shows a cross at the end of the chip. Called when the cross is pressed.
- `String? deleteLabel`: The name of the cross, for a screen reader. By default "Delete" and the text on the chip.
- `Widget? icon`: An icon before the text.
- `bool enabled = true`: Whether the chip can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: Its states, to read or to set.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingChip(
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
