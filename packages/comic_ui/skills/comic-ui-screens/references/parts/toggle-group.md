# Toggle group: `ComicToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`ComicSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`ComicButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`ComicCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`ComicToggleGroup<T>(…)`

- `Widget Function(BuildContext, T)? labelBuilder`: Draws a button's words as a widget in place of `labelOf`'s string, which stays what a screen reader reads.
- `required List<T> values`: List and Grid, in reading order.
- `required Set<T> selected`: Current layout.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Receives the new selection.
- `required String Function(T) labelOf`: A value's words, and its name for a screen reader.
- `Widget? Function(T)? iconOf`: A value's glyph, if it has one.
- `bool iconOnly = false`: Shows each glyph alone (give every value an icon).
- `bool multiSelectionEnabled = false`: Any number can be on; otherwise one at a time.
- `bool emptySelectionAllowed = false`: The last one can be turned off.
- `bool Function(T)? isEnabled`: Whether a value can be pressed; null: all.
- `String? semanticLabel`: Names the group.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicToggleGroup<String>(
        semanticLabel: 'Layout',
        values: const ['List', 'Grid'],
        labelOf: (layout) => layout,
        selected: layout,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
