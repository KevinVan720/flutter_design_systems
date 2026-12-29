# Toggle group: `MinimalToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`MinimalSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`MinimalButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`MinimalCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`MinimalToggleGroup<T>(…)`

- `required List<MinimalToggleItem<T>> items`: List and Grid, in reading order.
- `required Set<T> selected`: Current layout.
- `ValueChanged<Set<T>>? onSelectionChanged`: Receives the new selection.
- `bool multiSelectionEnabled = false`: Whether any number may be on.
- `bool emptySelectionAllowed = false`: Whether a one-choice group may be left with none on.
- `String? semanticLabel`: Names the group.
- `bool small = false`: The 28 px register, for a dense toolbar.
- `bool outlined = true`: Draw the strip around the toggles (the default), or leave them loose.

## Its pieces

`MinimalToggleItem<T>(value, …)`

- `T value`: What turning this toggle on reports.
- `Widget? label`: The toggle's words.
- `Widget? icon`: A glyph before the text, or alone.
- `String? semanticLabel`: What a screen reader calls it; the `label` unstated.
- `bool enabled = true`: Whether it can be pressed.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalToggleGroup<String>(
        semanticLabel: 'Layout',
        items: const [
          MinimalToggleItem('List', label: Text('List')),
          MinimalToggleItem('Grid', label: Text('Grid')),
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
