# Toolbar: `OneToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`OneButtonGroup`](button-group.md) for two to four buttons.
- [`OneMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`OneAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`OneToolbar(…)`

- `required List<Widget> children`: The buttons, in reading order.
- `String? semanticLabel`: The name of the toolbar, for a screen reader.
- `Axis direction = Axis.horizontal`: Whether the buttons are in a row or in a column.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds a More button for the buttons that do not fit. Without it the row scrolls.
- `bool framed = true`: Whether the toolbar has a background and an outline.
- `bool isFloating = false`: Whether it floats over the page, as a phone's bar of places does, rather than stand on it.

## Its pieces

`OneToolbarDivider(…)`

- `Axis direction = Axis.horizontal`: The way the bar runs.

Used with it: [`OneButton`](button.md), [`OneIconButton`](icon-button.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:one_design_ui/one_design_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  bool bold = false;
  bool italic = false;
  bool underline = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      OneToolbar(
        semanticLabel: 'Text formatting',
        children: [
          OneIconButton.plain(
            icon: const Text('B'),
            semanticLabel: 'Bold',
            isSelected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          OneIconButton.plain(
            icon: const Text('I'),
            semanticLabel: 'Italic',
            isSelected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          OneIconButton.plain(
            icon: const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
            semanticLabel: 'Underline',
            isSelected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          const OneToolbarDivider(),
          OneButton.text(
            onPressed: () => setState(() => bold = italic = underline = false),
            child: const Text('Clear formatting'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Pack the tent before Friday.',
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : null,
          fontStyle: italic ? FontStyle.italic : null,
          decoration: underline ? TextDecoration.underline : null,
        ),
      ),
    ],
  );
}
```
