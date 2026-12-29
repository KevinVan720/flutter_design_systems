# Toolbar: `ClayButtonGroup`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`ClayMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`ClayTopBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`ClayButtonGroup(…)`

- `required List<ClayButtonGroupItem> items`: Bold, Italic and Underline keys that stay pressed into the slab while `selected`, and Clear formatting.
- `bool iconsOnly = false`: Keys show their glyphs only; their labels become the screen reader's names.
- `String? semanticLabel`: Names the toolbar for assistive technology.

## Its pieces

`ClayButtonGroupItem(…)`

- `required Widget label`: What the key says; with `ClayButtonGroup.iconsOnly`, what a screen reader and the tooltip say.
- `required VoidCallback? onPressed`: What the key does; null disables it.
- `Widget? icon`: The key's glyph, before its text: an `Icon` or any widget, drawn at the key's icon size in its text colour.
- `bool? selected`: Whether the key latches: on (true) it stays pressed into the slab, as a key held down, and a screen reader hears it selected; off (false) it stands at rest.

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:clay_ui/clay_ui.dart';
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
      ClayButtonGroup(
        semanticLabel: 'Text formatting',
        iconsOnly: true,
        items: [
          ClayButtonGroupItem(
            label: const Text('Bold'),
            icon: const Icon(LucideIcons.bold),
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          ClayButtonGroupItem(
            label: const Text('Italic'),
            icon: const Icon(LucideIcons.italic),
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          ClayButtonGroupItem(
            label: const Text('Underline'),
            icon: const Icon(LucideIcons.underline),
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          ClayButtonGroupItem(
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
