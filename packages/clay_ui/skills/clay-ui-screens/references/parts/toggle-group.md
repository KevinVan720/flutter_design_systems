# Toggle group: `ClayToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`ClaySegmentedButton`](segmented-control.md) when exactly one is always on.
- [`ClayButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`ClayCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`ClayToggleGroup<T>(…)`

- `required List<ClayToggle<T>> toggles`: The toggles, in order.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: The new set of values on; null disables the group.
- `bool multiSelectionEnabled = true`: Whether any number may be on; false makes it one choice of several.
- `bool emptySelectionAllowed = true`: Whether every toggle may be off at once.
- `bool iconsOnly = false`: Whether the toggles show their glyphs only.
- `String? semanticLabel`: What a screen reader calls the group.

## Its pieces

`ClayToggle<T>(…)`

- `required T value`: What choosing it means.
- `required Widget label`: What it says; with `ClayToggleGroup.iconsOnly`, what a screen reader says.
- `Widget? icon`: Its glyph: an `Icon` or any widget, drawn at the toggle's icon size in its text colour.
- `bool enabled = true`: Whether it can be pressed.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:clay_ui/clay_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  Set<String> layout = {'List'};

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ClayToggleGroup<String>(
        semanticLabel: 'Layout',
        toggles: const [
          ClayToggle(value: 'List', label: Text('List')),
          ClayToggle(value: 'Grid', label: Text('Grid')),
        ],
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        selected: layout,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
