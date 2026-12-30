# Toolbar: `NeumorphicToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`NeumorphicButtonGroup`](button-group.md) for two to four buttons.
- [`NeumorphicMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`NeumorphicAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`NeumorphicToolbar(…)`

- `required List<Widget> children`: Bold, Italic and Underline toggles and Clear formatting, in reading order.
- `String? semanticLabel`: Names the toolbar for assistive technology.
- `Axis direction = Axis.horizontal`: Along a row, or down a column.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds a "More" control for the controls that do not fit (a `NeumorphicMenu` of them, say), given the indexes of the hidden `children`; null: the line scrolls along instead.

Used with it: [`NeumorphicButton`](button.md), [`NeumorphicIconButton`](icon-button.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicToolbar(
        semanticLabel: 'Text formatting',
        children: [
          // Letters for icons: they keep an icon's size at every text size.
          NeumorphicIconButton(
            ExcludeSemantics(
              child: Text(
                'B',
                style: TextStyle(fontWeight: FontWeight.w700),
                textScaler: TextScaler.noScaling,
              ),
            ),
            semanticLabel: 'Bold',
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          NeumorphicIconButton(
            ExcludeSemantics(
              child: Text(
                'I',
                style: TextStyle(fontStyle: FontStyle.italic),
                textScaler: TextScaler.noScaling,
              ),
            ),
            semanticLabel: 'Italic',
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          NeumorphicIconButton(
            ExcludeSemantics(
              child: Text(
                'U',
                style: TextStyle(decoration: TextDecoration.underline),
                textScaler: TextScaler.noScaling,
              ),
            ),
            semanticLabel: 'Underline',
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          NeumorphicButton(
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
