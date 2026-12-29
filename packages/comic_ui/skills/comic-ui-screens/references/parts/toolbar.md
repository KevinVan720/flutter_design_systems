# Toolbar: `ComicButtonGroup`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`ComicMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`ComicAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`ComicButtonGroup(…)`

- `required List<ComicButtonGroupItem> items`: Bold, Italic and Underline actions that take the chosen fill while `selected`, and Clear formatting.
- `String? semanticLabel`: Names the toolbar for assistive technology.

## Its pieces

`ComicButtonGroupItem(label, …)`

- `String label`: Its text, and its name for a screen reader.
- `Widget? labelWidget`: The label as a widget, drawn in its place: a `Text` is lettered as the string is; any other widget is laid out as given.
- `Widget? icon`: An optional glyph before the text.
- `VoidCallback? onPressed`: Called when pressed; null disables this one.
- `bool iconOnly = false`: Shows the glyph alone (give it an `icon`).
- `bool? selected`: Whether the action stays on (bold, italic): on (true) it takes the toggle group's chosen fill and a screen reader hears it selected; off (false) it stands plain.

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:comic_ui/comic_ui.dart';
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
      ComicButtonGroup(
        semanticLabel: 'Text formatting',
        items: [
          ComicButtonGroupItem(
            'Bold',
            icon: const Icon(LucideIcons.bold),
            iconOnly: true,
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          ComicButtonGroupItem(
            'Italic',
            icon: const Icon(LucideIcons.italic),
            iconOnly: true,
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          ComicButtonGroupItem(
            'Underline',
            icon: const Icon(LucideIcons.underline),
            iconOnly: true,
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          ComicButtonGroupItem(
            'Clear formatting',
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
