# Toolbar: `TermToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`TermButtonGroup`](button-group.md) for two to four buttons.
- [`TermMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`TermTopBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`TermToolbar(…)`

- `required List<Widget> children`: The controls, such as `TermIconButton`s.
- `String? semanticLabel`: The name for a screen reader.
- `Axis direction = Axis.horizontal`: Whether they are side by side or below each other.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds a button for the controls that don't fit, by their indexes in `children`; null makes the row scroll.

Used with it: [`TermButton`](button.md), [`TermIconButton`](icon-button.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermToolbar(
        semanticLabel: 'Text formatting',
        children: [
          TermIconButton(
            glyph: const Text(
              'B',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            semanticLabel: 'Bold',
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          TermIconButton(
            glyph: const Text(
              'I',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            semanticLabel: 'Italic',
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          TermIconButton(
            glyph: const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
            semanticLabel: 'Underline',
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          TermButton(
            label: const Text('Clear formatting'),
            onPressed: () => setState(() => bold = italic = underline = false),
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
