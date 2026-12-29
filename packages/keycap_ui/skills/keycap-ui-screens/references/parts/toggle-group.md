# Toggle group: `KeycapToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`KeycapSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`KeycapToolbar`](button-group.md) for actions, which don’t stay on.
- [`KeycapCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`KeycapToggleGroup<T>(…)`

- `required List<KeycapToggleOption<T>> options`: The keys.
- `required Set<T> selected`: The keys that are down.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the keys now down; null turns the group off.
- `bool multiSelectionEnabled = true`: Whether several keys can be down at once.
- `bool emptySelectionAllowed = true`: Whether every key can be let up.
- `String? semanticLabel`: The group's name, for a screen reader.

## Its pieces

`KeycapToggleOption<T>(…)`

- `required T value`: What latching this key chooses.
- `Widget? icon`: Its glyph.
- `Widget? label`: Its text.
- `String? semanticLabel`: What a screen reader says; `label` when null (needed for a glyph alone).
- `bool enabled = true`: Whether it can be pressed.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          KeycapToggleOption(value: 'List', label: Text('List')),
          KeycapToggleOption(value: 'Grid', label: Text('Grid')),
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
