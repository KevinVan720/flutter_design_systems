# Toggle group: `LacquerToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`LacquerSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`LacquerButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`LacquerCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`LacquerToggleGroup<T>(…)`

- `required List<LacquerToggle<T>> toggles`: The toggles, in order.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the new set of values on; null turns the group off.
- `bool multiSelectionEnabled = true`: Whether any number may be on; false makes it one choice of several.
- `bool emptySelectionAllowed = true`: Whether every toggle may be off at once.
- `bool iconsOnly = false`: Whether the toggles show their icons alone.
- `String? semanticLabel`: The group's name, for a screen reader.

## Its pieces

`LacquerToggle<T>(…)`

- `required T value`: What turning it on means.
- `required Widget label`: Its text; with `LacquerToggleGroup.iconsOnly`, its name to a screen reader.
- `Widget? icon`: A glyph before the text.
- `bool enabled = true`: Whether it can be pressed.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerToggleGroup<String>(
        semanticLabel: 'Layout',
        toggles: const [
          LacquerToggle(value: 'List', label: Text('List')),
          LacquerToggle(value: 'Grid', label: Text('Grid')),
        ],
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
