# Toolbar: `CivicToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`CivicButtonGroup`](button-group.md) for two to four buttons.
- [`CivicTopBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`CivicToolbar(…)`

- `required List<Widget> children`: Bold, Italic and Underline toggles and Clear formatting, in reading order.
- `String? semanticLabel`: Names the toolbar for assistive technology.
- `Axis direction = Axis.horizontal`: Along a row, or down a column.

Used with it: [`CivicButton`](button.md), [`CivicIconButton`](icon-button.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:civic_ui/civic_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
      CivicToolbar(
        semanticLabel: 'Text formatting',
        children: [
          CivicIconButton(
            icon: const Icon(LucideIcons.bold),
            semanticLabel: 'Bold',
            isSelected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          CivicIconButton(
            icon: const Icon(LucideIcons.italic),
            semanticLabel: 'Italic',
            isSelected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          CivicIconButton(
            icon: const Icon(LucideIcons.underline),
            semanticLabel: 'Underline',
            isSelected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          CivicButton.secondary(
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
