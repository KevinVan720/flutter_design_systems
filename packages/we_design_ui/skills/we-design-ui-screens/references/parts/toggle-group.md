# Toggle group: `WeToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`WeSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`WeButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`WeCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`WeToggleGroup<T>(…)`

- `required List<WeSegment<T>> options`: The choices.
- `required Set<T> selected`: What is on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with what is on after a press; null turns the group off.
- `bool multiSelectionEnabled = true`: Whether more than one can be on.
- `bool emptySelectionAllowed = true`: Whether none can be on.
- `bool iconsOnly = false`: Whether an option with an icon shows that alone.
- `bool expanded = false`: Whether they share the whole width.
- `String? semanticLabel`: The group's name for a screen reader.

## Its pieces

`WeSegment<T>(…)`

- `required T value`: What it stands for.
- `required String label`: Its words.
- `Widget? icon`: An icon before them.
- `String? semanticLabel`: What a screen reader says in place of `label`.
- `bool enabled = true`: Whether it can be chosen.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          WeSegment(value: 'List', label: 'List'),
          WeSegment(value: 'Grid', label: 'Grid'),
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
