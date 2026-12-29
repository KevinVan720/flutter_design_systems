# Toggle group: `SketchSegmentedButton`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`SketchButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`SketchCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`SketchSegmentedButton<T>(…)`

- `required List<SketchSegment<T>> segments`: The segments, in order.
- `required Set<T> selected`: The chosen values.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the new choice; null turns the row off.
- `bool multiSelectionEnabled = false`: Whether several can be chosen.
- `bool emptySelectionAllowed = false`: Whether none may be.
- `bool expand = true`: Whether the segments share the width they are given; when their text don't fit side by side they stack whatever this says.
- `String? semanticLabel`: What a screen reader calls the row.

## Its pieces

`SketchSegment<T>(…)`

- `required T value`: What choosing it chooses.
- `required String label`: Its text.
- `Widget? icon`: A glyph before its text.
- `Widget? badge`: A small count after its text, beside it: a `SketchBadge`, say.
- `String? semanticLabel`: Its name for a screen reader, when its text is not, or not alone: a `badge`'s figure is not heard, so say what it counts here ("Open, 4 tasks").

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchSegmentedButton<String>(
        semanticLabel: 'Layout',
        expand: false,
        segments: const [
          SketchSegment(value: 'List', label: 'List'),
          SketchSegment(value: 'Grid', label: 'Grid'),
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
