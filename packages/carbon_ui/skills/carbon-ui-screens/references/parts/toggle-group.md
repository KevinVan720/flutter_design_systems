# Toggle group: `CarbonSegmentedButton`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`CarbonButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`CarbonCheckboxOptions`](checkbox-group.md) for an answer in a form.

## How it is made

`CarbonSegmentedButton<T>(…)`

- `required List<CarbonSegment<T>> segments`: The segments, in order.
- `required Set<T> selected`: The chosen values.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the new choice; null turns the row off.
- `bool multiSelectionEnabled = false`: Whether several can be chosen.
- `bool emptySelectionAllowed = false`: Whether none may be.
- `bool expand = true`: Whether the segments share the width they are given; when their text don't fit side by side they stack whatever this says.
- `String? semanticLabel`: What a screen reader calls the row.

## Its pieces

`CarbonSegment<T>(…)`

- `required T value`: What it stands for.
- `required String label`: Its label.
- `Widget? icon`: An icon before the label.
- `Widget? badge`: Something after the label, such as a `CarbonBadge`.
- `String? semanticLabel`: The name for a screen reader, such as "Open, 4 tasks"; null uses the label.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      // Sketch's toggle group is its segmented button.
      CarbonSegmentedButton<String>(
        semanticLabel: 'Layout',
        expand: false,
        segments: const [
          CarbonSegment(value: 'List', label: 'List'),
          CarbonSegment(value: 'Grid', label: 'Grid'),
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
