# Chips: `SpectrumTag`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`SpectrumBadge`](tag.md) for a label that only informs.
- [`SpectrumSegmentedControl`](segmented-control.md) when exactly one is always on.
- [`SpectrumTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`SpectrumTag(…)`

- `required Widget label`: The text of the tag.
- `Widget? icon`: An icon before the text.
- `bool selected = false`: Whether the tag is on.
- `ValueChanged<bool>? onSelected`: Called with the new value when the tag is pressed.
- `VoidCallback? onPressed`: Called when the tag is pressed, for one that does something instead of being on or off.
- `VoidCallback? onRemoved`: Shows a cross at the end of the tag. Called when the cross is pressed.
- `String? removeLabel`: The name of the cross, for a screen reader. By default "Delete" and the text of the tag.
- `bool emphasized = false`: Whether a tag that is on is blue and not black.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node of a tag that can be pressed; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumTag(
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
