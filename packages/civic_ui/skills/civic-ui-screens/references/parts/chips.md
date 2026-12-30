# Chips: `CivicChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`CivicTag`](tag.md) for a label that only informs.
- [`CivicSegmentedControl`](segmented-control.md) when exactly one is always on.
- [`CivicMultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`CivicChip(…)`

- `required Widget label`: The label.
- `required bool selected`: Whether it is on.
- `required ValueChanged<bool>? onSelected`: Called with the new value; null disables it.
- `Widget? icon`: An icon before the label.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`CivicChip.removable(…)`: A chip that is removed with a press. Also takes `required VoidCallback? onDeleted`, `String? deleteLabel`. Without `selected`, `onSelected`.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:civic_ui/civic_ui.dart';

class FilterSaved extends StatefulWidget {
  const FilterSaved({super.key});
  @override
  State<FilterSaved> createState() => _FilterSavedState();
}

class _FilterSavedState extends State<FilterSaved> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicChip(
        label: Text('Saved'),
        selected: saved,
        onSelected: (on) => setState(() => saved = on),
      ),
      Text(saved ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
