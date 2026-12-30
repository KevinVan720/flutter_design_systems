# Toggle group: `PolariscopeToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`PolariscopeSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`PolariscopeButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`PolariscopeCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`PolariscopeToggleGroup<T>(…)`

- `required List<PolariscopeToggleOption<T>> options`: The toggles, in reading order. Up to five show grooves between them.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the values on after a press; null turns the group off.
- `bool multiSelectionEnabled = true`: Whether more than one can be on.
- `bool emptySelectionAllowed = true`: Whether all can be off.
- `bool iconsOnly = false`: Whether the toggles show only their icons (each heard by its label).
- `bool expanded = false`: Whether it fills the width it is given, the toggles sharing it.
- `String? semanticLabel`: What a screen reader calls the group.

## Its pieces

`PolariscopeToggleOption<T>(…)`

- `required T value`: The value that choosing it gives.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be chosen.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          PolariscopeToggleOption(value: 'List', label: 'List'),
          PolariscopeToggleOption(value: 'Grid', label: 'Grid'),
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
