# Toggle group: `Fluent2ToolbarToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`Fluent2SegmentedButton`](segmented-control.md) when exactly one is always on.
- [`Fluent2ToolbarGroup`](button-group.md) for actions, which don’t stay on.
- [`Fluent2CheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`Fluent2ToolbarToggleGroup<T>(…)`

- `required List<Fluent2ToolbarToggle<T>> toggles`: List and Grid, in reading order.
- `required Set<T> selected`: Current layout.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Receives the new selection.
- `required String semanticLabel`: Names the group.
- `bool multiSelectionEnabled = false`: Whether any number may be chosen (ToolbarToggleButtons); false is one choice (a ToolbarRadioGroup).
- `bool emptySelectionAllowed = false`: Whether a one-choice group may be left with none chosen.
- `bool vertical = false`: Whether the toggles stand one under another.

## Its pieces

`Fluent2ToolbarToggle<T>(value, …)`

- `T value`: What the toggle stands for in the group's selection.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).
- `required Widget icon`: The toggle's glyph.
- `required String label`: The toggle's words, shown with `showLabel` or read as its name.
- `Widget? checkedIcon`: The glyph it wears while chosen; null wears `icon`'s filled twin.
- `bool showLabel = false`: Draws the text after the glyph.
- `bool enabled = true`: False puts this toggle out of use.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2ToolbarToggleGroup<String>(
        semanticLabel: 'Layout',
        toggles: const [
          Fluent2ToolbarToggle(
            'List',
            icon: Icon(Fluent2Icons.list),
            label: 'List',
          ),
          Fluent2ToolbarToggle(
            'Grid',
            icon: Icon(Fluent2Icons.grid),
            label: 'Grid',
          ),
        ],
        selected: layout,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
