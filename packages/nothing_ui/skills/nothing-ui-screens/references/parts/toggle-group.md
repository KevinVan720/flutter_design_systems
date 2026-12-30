# Toggle group: `NothingToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`NothingSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`NothingButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`NothingCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`NothingToggleGroup<T>(…)`

- `required List<NothingSegment<T>> options`: The toggles, in reading order. Each is a `NothingSegment`.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the values that are on after a press. Null disables the group.
- `bool multiSelectionEnabled = true`: Whether several can be on at once.
- `bool emptySelectionAllowed = true`: Whether all of them can be off.
- `bool iconsOnly = false`: Whether to show only the icons. A screen reader still reads the labels.
- `bool expand = false`: Whether the toggles share the whole width.
- `String? semanticLabel`: The name of the group, for a screen reader.

## Its pieces

`NothingSegment<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: Its label.
- `Widget? icon`: The icon before the label.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `bool enabled = true`: Whether it can be chosen.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          NothingSegment(value: 'List', label: 'List'),
          NothingSegment(value: 'Grid', label: 'Grid'),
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
