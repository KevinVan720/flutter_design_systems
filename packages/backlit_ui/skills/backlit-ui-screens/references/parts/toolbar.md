# Toolbar: `BacklitToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`BacklitButtonGroup`](button-group.md) for two to four buttons.
- [`BacklitMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`BacklitAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`BacklitToolbar(…)`

- `required List<Widget> children`: The buttons, in reading order: usually `BacklitIconButton`s.
- `String? semanticLabel`: Names the toolbar for assistive technology.
- `Axis direction = Axis.horizontal`: Along a row, or down a column.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds a More button for the buttons that do not fit; null: the row scrolls instead.
- `bool framed = true`: Whether the buttons stand on a panel.

## Its pieces

`BacklitToolbarDivider(…)`

- `Axis direction = Axis.horizontal`: The way the bar runs.

Used with it: [`BacklitButton`](button.md), [`BacklitIconButton`](icon-button.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitToolbar(
        semanticLabel: 'Text formatting',
        children: [
          BacklitIconButton.plain(
            icon: const Text('B'),
            semanticLabel: 'Bold',
            isSelected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          BacklitIconButton.plain(
            icon: const Text('I'),
            semanticLabel: 'Italic',
            isSelected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          BacklitIconButton.plain(
            icon: const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
            semanticLabel: 'Underline',
            isSelected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          const BacklitToolbarDivider(),
          BacklitButton.text(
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
