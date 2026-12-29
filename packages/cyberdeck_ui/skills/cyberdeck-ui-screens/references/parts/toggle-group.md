# Toggle group: `CyberdeckToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`CyberdeckSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`CyberdeckButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`CyberdeckCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`CyberdeckToggleGroup<T>(…)`

- `required List<T> options`: The toggleable values, in display order.
- `required Set<T> selected`: The currently selected values.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the updated selection; null disables the group.
- `String Function(T)? labelOf`: Text label for each option; defaults to `value.toString()`.
- `Widget Function(BuildContext, T, Set<WidgetState>)? itemBuilder`: Builds an option's content in its states; a `Text` of `labelOf`'s words when null.
- `Widget? Function(T)? iconOf`: Optional leading icon for each option.
- `bool multiSelectionEnabled = true`: Whether multiple options may be selected at once.
- `bool emptySelectionAllowed = true`: Whether all options may be deselected.
- `String? semanticLabel`: Semantic group name for screen readers.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const ['List', 'Grid'],
        labelOf: (layout) => layout,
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
