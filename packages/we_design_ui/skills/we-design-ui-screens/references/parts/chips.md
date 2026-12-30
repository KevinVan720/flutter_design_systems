# Chips: `WeChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`WeTag`](tag.md) for a label that only informs.
- [`WeSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`WeTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`WeChip(…)`

- `required Widget label`: Its words.
- `String? count`: How many it finds, small after its words.
- `bool selected = false`: Whether it is on.
- `ValueChanged<bool>? onSelected`: Called with the value a press asks for. Without it and `onPressed` the chip only says something.
- `VoidCallback? onPressed`: Called on a press, for a chip that acts.
- `VoidCallback? onDeleted`: Called by the cross at its end; without it there is no cross.
- `String? deleteLabel`: What a screen reader says for the cross; the localized "Delete" and the chip's words when null.
- `Widget? icon`: An icon before the words.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeChip(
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
