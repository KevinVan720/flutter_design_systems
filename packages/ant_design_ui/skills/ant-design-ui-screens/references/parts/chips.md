# Chips: `AntCheckableTag`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`AntTag`](tag.md) for a label that only informs.
- [`AntSegmented`](segmented-control.md) when exactly one is always on.
- [`AntMultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`AntCheckableTag(…)`

- `required bool checked`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with whether it is on; null turns it off for good.
- `Widget? icon`: An icon before the word.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? semanticLabel`: What a screen reader says in place of the word.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `required Widget child`: The word.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntCheckableTag(
        checked: savedOnly,
        onChanged: (next) => setState(() => savedOnly = next),
        child: const Text('Saved'),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
