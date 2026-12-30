# Toolbar: `StudioToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`StudioKeyRow`](button-group.md) for two to four buttons.
- [`StudioMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`StudioAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`StudioToolbar(…)`

- `required List<Widget> children`: Bold, Italic and Underline toggles and Clear formatting, in reading order.
- `String? semanticLabel`: Names the toolbar for assistive technology.
- `Axis direction = Axis.horizontal`: Along a row, or down a column.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds a More control for the controls that do not fit; null: the bank scrolls instead.

Used with it: [`StudioButton`](button.md), [`StudioIconButton`](icon-button.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioToolbar(
        semanticLabel: 'Text formatting',
        children: [
          // Letters for icons: they keep an icon's size at every text size.
          StudioIconButton(
            icon: const Text(
              'B',
              style: TextStyle(fontWeight: FontWeight.w700),
              textScaler: TextScaler.noScaling,
            ),
            tooltip: 'Bold',
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          StudioIconButton(
            icon: const Text(
              'I',
              style: TextStyle(fontStyle: FontStyle.italic),
              textScaler: TextScaler.noScaling,
            ),
            tooltip: 'Italic',
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          StudioIconButton(
            icon: const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
              textScaler: TextScaler.noScaling,
            ),
            tooltip: 'Underline',
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          StudioButton.text(
            const Text('Clear formatting'),
            onPressed: () => setState(() => bold = italic = underline = false),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Builder(
        builder: (context) => Text(
          'Pack the tent before Friday.',
          style: StudioTheme.of(context).textTheme.body.copyWith(
            color: StudioTheme.of(context).colors.legend,
            fontWeight: bold ? FontWeight.w700 : null,
            fontStyle: italic ? FontStyle.italic : null,
            decoration: underline ? TextDecoration.underline : null,
          ),
        ),
      ),
    ],
  );
}
```
