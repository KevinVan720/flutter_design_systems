# Toolbar: `KeycapToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`KeycapMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`KeycapAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`KeycapToolbar(…)`

- `required List<Widget> children`: Bold, Italic and Underline toggles and Clear formatting, in reading order.
- `required String semanticLabel`: Names the toolbar for assistive technology.
- `bool? expand`: Whether the keys share the row's width; by the screen's width when null (below 600 they do).
- `Widget? trailing`: Something set at the row's far end (a word count), only when the keys keep their own widths.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds a "More" key for the keys that do not fit (a `KeycapMenu` of them, say), given the indexes of the hidden `children`, while the keys keep their own widths and there is no `trailing`; null: the row scrolls along instead.

Used with it: [`KeycapButton`](button.md), [`KeycapIconButton`](icon-button.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapToolbar(
        semanticLabel: 'Text formatting',
        expand: false,
        children: [
          // Letters for icons: they keep an icon's size at every text size.
          KeycapIconButton(
            icon: const Text(
              'B',
              style: TextStyle(fontWeight: FontWeight.w700),
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Bold',
            isSelected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          KeycapIconButton(
            icon: const Text(
              'I',
              style: TextStyle(fontStyle: FontStyle.italic),
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Italic',
            isSelected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          KeycapIconButton(
            icon: const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Underline',
            isSelected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          KeycapButton(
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
