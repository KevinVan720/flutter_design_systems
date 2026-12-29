# Toolbar: `GlossButtonGroup`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`GlossMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`GlossTopBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`GlossButtonGroup(…)`

- `required List<GlossButtonGroupItem> items`: Bold, Italic and Underline keys that stay sunk into the trough while `selected`, and Clear formatting.
- `bool iconsOnly = false`: Keys show their glyphs only; their labels become the screen reader's names.
- `String? semanticLabel`: Names the toolbar for assistive technology.

## Its pieces

`GlossButtonGroupItem(…)`

- `required Widget label`: What the key says; with `GlossButtonGroup.iconsOnly`, what a screen reader and the tooltip say.
- `String? semanticLabel`: Spoken name for content that has no plain text.
- `required VoidCallback? onPressed`: What the key does; null disables it.
- `Widget? icon`: The key's glyph, before its text: an `Icon` (sized and coloured by the key), an SVG, a painted mark.
- `bool? selected`: Whether the key latches: on (true) it stays sunk into the trough, as a key held down, and a screen reader hears it selected; off (false) it stands up.

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:gloss_ui/gloss_ui.dart';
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
      GlossButtonGroup(
        semanticLabel: 'Text formatting',
        iconsOnly: true,
        items: [
          GlossButtonGroupItem(
            label: const Text('Bold'),
            icon: const Icon(LucideIcons.bold),
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          GlossButtonGroupItem(
            label: const Text('Italic'),
            icon: const Icon(LucideIcons.italic),
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          GlossButtonGroupItem(
            label: const Text('Underline'),
            icon: const Icon(LucideIcons.underline),
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          GlossButtonGroupItem(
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
