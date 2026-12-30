# Toolbar: `MinimalToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`MinimalButtonGroup`](button-group.md) for two to four buttons.
- [`MinimalMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`MinimalAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`MinimalToolbar(…)`

- `required List<Widget> children`: Bold, Italic and Underline toggles and Clear formatting, in reading order.
- `String? semanticLabel`: Names the toolbar for assistive technology.
- `Axis direction = Axis.horizontal`: Along a row, or down a column.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds a More control for the commands that do not fit; null: the strip scrolls instead.

## Its pieces

`MinimalButtonVariant`: `primary`, `secondary`, `ghost`, `destructive`

`MinimalIconButtonVariant`: `outline`, `ghost`, `secondary`, `primary`

Used with it: [`MinimalButton`](button.md), [`MinimalIconButton`](icon-button.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalToolbar(
        semanticLabel: 'Text formatting',
        children: [
          // Letters for icons: they keep an icon's size at every text size.
          MinimalIconButton(
            const Text(
              'B',
              style: TextStyle(fontWeight: FontWeight.w700),
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Bold',
            selected: bold,
            variant: MinimalIconButtonVariant.ghost,
            onPressed: () => setState(() => bold = !bold),
          ),
          MinimalIconButton(
            const Text(
              'I',
              style: TextStyle(fontStyle: FontStyle.italic),
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Italic',
            selected: italic,
            variant: MinimalIconButtonVariant.ghost,
            onPressed: () => setState(() => italic = !italic),
          ),
          MinimalIconButton(
            const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Underline',
            selected: underline,
            variant: MinimalIconButtonVariant.ghost,
            onPressed: () => setState(() => underline = !underline),
          ),
          MinimalButton(
            variant: MinimalButtonVariant.ghost,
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
