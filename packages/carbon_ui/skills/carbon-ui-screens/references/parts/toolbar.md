# Toolbar: `CarbonToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`CarbonButtonGroup`](button-group.md) for two to four buttons.
- [`CarbonMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`CarbonAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`CarbonToolbar(…)`

- `required List<Widget> children`: Bold, Italic and Underline toggles and Clear formatting, in reading order.
- `String? semanticLabel`: Names the toolbar for assistive technology.
- `Axis direction = Axis.horizontal`: Along a row, or down a column.

Used with it: [`CarbonButton`](button.md), [`CarbonIconButton`](icon-button.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonToolbar(
        semanticLabel: 'Text formatting',
        children: [
          CarbonIconButton(
            icon: const Text(
              'B',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            semanticLabel: 'Bold',
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          CarbonIconButton(
            icon: const Text(
              'I',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            semanticLabel: 'Italic',
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          CarbonIconButton(
            icon: const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
            semanticLabel: 'Underline',
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          CarbonButton.text(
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
