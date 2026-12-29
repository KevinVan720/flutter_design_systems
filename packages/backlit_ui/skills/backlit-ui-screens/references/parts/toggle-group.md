# Toggle group: `BacklitToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`BacklitSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`BacklitButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`BacklitCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`BacklitToggleGroup<T>(…)`

- `required List<BacklitSegment<T>> options`: The toggles, in reading order: each a `BacklitSegment`.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the values on after a press; null turns the group off.
- `bool multiSelectionEnabled = true`: Whether more than one can be on.
- `bool emptySelectionAllowed = true`: Whether all can be off.
- `bool iconsOnly = false`: Whether the toggles show only their icons (each heard by its label).
- `bool expanded = false`: Whether it fills the width it is given, the toggles sharing it.
- `String? semanticLabel`: What a screen reader calls the group.

## Its pieces

`BacklitSegment<T>(…)`

- `required T value`: What it stands for.
- `required String label`: Its words.
- `Widget? icon`: An icon before them.
- `String? semanticLabel`: What a screen reader says in place of `label`.
- `bool enabled = true`: Whether it can be chosen.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          BacklitSegment(value: 'List', label: 'List'),
          BacklitSegment(value: 'Grid', label: 'Grid'),
        ],
        selected: layout,
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
