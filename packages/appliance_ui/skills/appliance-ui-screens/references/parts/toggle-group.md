# Toggle group: `ApplianceToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`ApplianceSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`ApplianceToolbar`](button-group.md) for actions, which don’t stay on.
- [`ApplianceCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`ApplianceToggleGroup<T>(…)`

- `required List<ApplianceToggleOption<T>> options`: List and Grid, in reading order.
- `required Set<T> selected`: Current layout.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Receives the new selection.
- `bool multiSelectionEnabled = false`: Whether any number of keys may stay down.
- `bool emptySelectionAllowed = false`: Whether every key may come up.
- `String? semanticLabel`: Names the group.

## Its pieces

`ApplianceToggleOption<T>(…)`

- `required T value`: What choosing it means.
- `required Widget label`: Its name, printed on the key: a `Text` in Appliance's lettering (its words said to a screen reader), or any widget as given.
- `Widget? icon`: A glyph on the key.
- `bool showLabel = true`: Whether the key prints `label` (false: the glyph alone, the label said only to a screen reader).
- `bool enabled = true`: Whether it can be chosen.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          ApplianceToggleOption(value: 'List', label: Text('List')),
          ApplianceToggleOption(value: 'Grid', label: Text('Grid')),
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
