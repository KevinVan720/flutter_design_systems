# Toggle group: `StreamlineToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`StreamlineSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`StreamlineButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`StreamlineCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`StreamlineToggleGroup<T>(…)`

- `required List<StreamlineToggleOption<T>> options`: The toggles, in reading order: piano keys in one bank.
- `required Set<T> selected`: The values that are on: their keys latch down.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the values on after a press; null turns the group off.
- `bool multiSelectionEnabled = true`: Whether more than one can be on.
- `bool emptySelectionAllowed = true`: Whether all can be off.
- `bool expanded = false`: Whether it fills the width it is given, the keys sharing it.
- `String? semanticLabel`: What a screen reader calls the group.

## Its pieces

`StreamlineToggleOption<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: Its name, engraved on its key.
- `Widget? icon`: An icon before the name.
- `bool enabled = true`: Whether it can be chosen.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          StreamlineToggleOption(value: 'List', label: 'List'),
          StreamlineToggleOption(value: 'Grid', label: 'Grid'),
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
