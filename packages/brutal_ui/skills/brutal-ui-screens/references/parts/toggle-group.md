# Toggle group: `BrutalToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`BrutalSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`BrutalButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`BrutalCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`BrutalToggleGroup<T>(…)`

- `required List<T> options`: List and Grid, in reading order.
- `required Set<T> selected`: Current layout.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Receives the new selection.
- `required String Function(T) labelOf`: The label of a value, or its name for a screen reader with `iconOf`.
- `Widget Function(T)? iconOf`: The icon of a value, shown instead of its label; null shows the labels.
- `bool multiSelectionEnabled = true`: Allows a single layout when false.
- `bool emptySelectionAllowed = true`: Keeps one layout selected when false.
- `String? semanticLabel`: Names the group.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const ['List', 'Grid'],
        labelOf: (layout) => layout,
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
