# Chips: `CyberdeckChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`CyberdeckTag`](tag.md) for a label that only informs.
- [`CyberdeckSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`CyberdeckTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`CyberdeckChip(…)`

- `required Widget label`: Its text: usually a `Text`, set in capitals.
- `bool selected = false`: Whether it is chosen.
- `ValueChanged<bool>? onSelected`: Called with the new choice; null turns it off.
- `Widget? icon`: An icon before the label.
- `FocusNode? focusNode`: Its focus node.
- `WidgetStatesController? statesController`: Its states, to read them or hold one on.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckChip(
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
