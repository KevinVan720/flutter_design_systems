# Toggle group: `TermToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`TermButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`TermCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`TermToggleGroup<T>(…)`

- `required List<T> options`: List and Grid, in reading order.
- `required Set<T> selected`: Current layout.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Receives the new selection.
- `required String Function(T) labelOf`: The text for an option: what a screen reader hears, and what the group measures to decide whether it fits on one line.
- `Widget Function(T)? labelBuilder`: An option's surface in place of `labelOf`'s text: an icon, an icon and text.
- `bool multiSelectionEnabled = false`: Whether each toggles on its own.
- `bool emptySelectionAllowed = false`: Whether the last chosen one may be pressed off.
- `bool Function(T)? isEnabled`: Whether an option can be pressed; null: every one.
- `String? semanticLabel`: Names the group.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const ['List', 'Grid'],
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
