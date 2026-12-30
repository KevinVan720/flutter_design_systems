# Chips: `KeycapChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`KeycapTag`](tag.md) for a label that only informs.
- [`KeycapSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`KeycapTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`KeycapChip(label, …)`

- `Widget label`: The label.
- `bool selected = false`: Whether it is selected.
- `ValueChanged<bool>? onSelected`: Called with the new value when it is pressed; null for a chip that isn't switched on and off.
- `VoidCallback? onDeleted`: Called when its remove button is pressed; null shows none.
- `String? deleteLabel`: The name of the remove button for a screen reader; null uses a text in the user's language.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapChip(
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
