# Chips: `RetroDesktopChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`RetroDesktopTag`](tag.md) for a label that only informs.
- [`RetroDesktopSegmentedButton`](segmented-control.md) when exactly one is always on.

## How it is made

`RetroDesktopChip(label, …)`

- `Widget label`: The label.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool selected = false`: Whether it is on.
- `Widget? leading`: What is right before the label, such as the "#" of a tag.
- `Widget? icon`: The icon before the label.
- `RetroDesktopButtonSize size = RetroDesktopButtonSize.medium`: Its size.
- `bool isEnabled = true`: Whether it can be used.
- `bool filter = false`: Whether it is a filter, which can be turned on and off.
- `VoidCallback? onDeleted`: Called when its remove button is pressed; null shows none.
- `String? deleteLabel`: The name of the remove button for a screen reader; null takes one in the app's language.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`RetroDesktopChip.outlined(…)`: A chip without a background, for one that adds something.

## Its pieces

`RetroDesktopButtonSize`: `small`, `medium`, `large`

Used with it: [`RetroDesktopSurface`](page.md).

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class FilterSaved extends StatefulWidget {
  const FilterSaved({super.key});
  @override
  State<FilterSaved> createState() => _FilterSavedState();
}

class _FilterSavedState extends State<FilterSaved> {
  bool savedOnly = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopChip(
          Text('Saved'),
          selected: savedOnly,
          onPressed: () => setState(() => savedOnly = !savedOnly),
        ),
        const SizedBox(height: 12),
        Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
      ],
    ),
  );
}
```
