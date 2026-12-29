# Toggle group: `RetroDesktopToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`RetroDesktopSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`RetroDesktopButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`RetroDesktopCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`RetroDesktopToggleGroup<T>(…)`

- `required List<T> values`: List and Grid, in reading order.
- `required Set<T> selected`: Current layout.
- `required ValueChanged<Set<T>>? onChanged`: Receives the new selection.
- `required String Function(T) labelOf`: Each value's text (its accessible name when `showLabels` is false).
- `Widget Function(BuildContext, T, Set<WidgetState>)? labelBuilder`: An item's label as a widget, drawn in its segment in `labelOf`'s place (a `Text` in the segment's capitals); `labelOf` stays what a screen reader reads.
- `Widget? Function(T)? iconOf`: Each value's glyph, if any.
- `bool showLabels = true`: Whether the text stands on the segments; false shows glyphs alone.
- `bool multiple = false`: Whether more than one can be held in at once.
- `bool allowEmpty = false`: Whether none may be held in.
- `bool Function(T)? isEnabled`: Whether a value can be toggled; null enables every one.
- `String? semanticLabel`: Names the group.

Used with it: [`RetroDesktopSurface`](page.md).

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  Set<String> layout = {'List'};

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopToggleGroup<String>(
          semanticLabel: 'Layout',
          values: const ['List', 'Grid'],
          labelOf: (layout) => layout,
          selected: layout,
          onChanged: (next) => setState(() => layout = next),
        ),
        const SizedBox(height: 12),
        Text('Layout: ${layout.single}'),
      ],
    ),
  );
}
```
