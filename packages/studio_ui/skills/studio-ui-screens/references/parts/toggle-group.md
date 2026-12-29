# Toggle group: `StudioToggleBank`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`StudioSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`StudioKeyRow`](button-group.md) for actions, which don’t stay on.
- [`StudioCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`StudioToggleBank<T>(…)`

- `required List<T> options`: List and Grid, in reading order.
- `required Set<T> selected`: Current layout.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Receives the new selection.
- `required String Function(T) labelOf`: Each key's legend (its name, when it shows a glyph).
- `Widget Function(BuildContext, T)? labelBuilder`: Each key's legend as a widget, in place of `labelOf`'s text (which stay its name): a `Text` is drawn in the key's lettering, its own style merged over it.
- `Widget Function(T)? iconOf`: Each key's glyph; null shows legends.
- `bool multiSelectionEnabled = true`: Allows a single layout when false.
- `bool emptySelectionAllowed = true`: Keeps one layout selected when false.
- `bool Function(T)? isEnabled`: Whether `value`'s key may be pressed.
- `String? semanticLabel`: Names the group.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioToggleBank<String>(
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
