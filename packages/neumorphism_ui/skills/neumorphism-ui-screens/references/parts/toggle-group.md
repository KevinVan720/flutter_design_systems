# Toggle group: `NeumorphicToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`NeumorphicSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`NeumorphicButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`NeumorphicCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`NeumorphicToggleGroup<T>(…)`

- `required String semanticLabel`: Names the group.
- `required List<NeumorphicButtonSegment<T>> items`: List and Grid, in reading order.
- `required Set<T> selected`: Current layout.
- `ValueChanged<Set<T>>? onChanged`: Receives the new selection.
- `bool multiple = true`: Whether any number may be on.
- `bool allowEmpty = true`: Whether a one-choice group may be left with none on.

## Its pieces

`NeumorphicButtonSegment<T>(value, …)`

- `T value`: The stable value represented by this segment.
- `required Widget label`: The text identifying this item or control.
- `Widget? icon`: The glyph displayed with the content.
- `String? semanticLabel`: Spoken text when the visible abbreviation needs expansion.
- `bool enabled = true`: Whether the control accepts user interaction.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicToggleGroup<String>(
        semanticLabel: 'Layout',
        items: const [
          NeumorphicButtonSegment('List', label: Text('List')),
          NeumorphicButtonSegment('Grid', label: Text('Grid')),
        ],
        multiple: false,
        allowEmpty: false,
        selected: layout,
        onChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
