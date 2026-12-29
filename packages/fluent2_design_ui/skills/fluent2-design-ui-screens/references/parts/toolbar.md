# Toolbar: `Fluent2Toolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`Fluent2ToolbarGroup`](button-group.md) for two to four buttons.
- [`Fluent2AppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`Fluent2Toolbar(…)`

- `required List<Fluent2ToolbarItem> items`: Bold, Italic and Underline toggles, a divider and Clear formatting.
- `Fluent2ToolbarSize size = Fluent2ToolbarSize.medium`: Fluent's toolbar size: its space round the commands.
- `bool vertical = false`: Stacks the commands in a column.
- `String? semanticLabel`: Names the toolbar for assistive technology.

## Its pieces

`Fluent2Icon(icon, …)`

- `IconData icon`: The regular design.
- `IconData? filled`: The filled design; Fluent's own twin of `icon` when null.
- `double? size`: The glyph's size; the `IconTheme`'s when null.
- `Color? color`: The glyph's colour; the `IconTheme`'s when null.
- `String? semanticLabel`: What a screen reader says; nothing when null, as most icons in a labelled part.

`Fluent2ToolbarItem.button(…)`

- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).
- `required Widget icon`: The item's glyph; null for a word-only item.
- `required String label`: The item's words, shown or read as its name.
- `required VoidCallback? onPressed`: Called when the item is pressed; null puts it out of use.
- `bool showLabel = false`: Draws the text after the glyph.

`Fluent2ToolbarItem.toggle(…)`: An on/off command: `checked` wears `checkedIcon` on the subtle selected surface; a press asks `onChanged` for the other state. Also takes `required bool checked`, `required ValueChanged<bool>? onChanged`, `Widget? checkedIcon`. Without `onPressed`.

`Fluent2ToolbarItem.divider(…)`: The hairline between two groups of commands. Without `icon`, `label`, `onPressed`, `showLabel`.

`Fluent2ToolbarSize`: `small`, `medium`, `large`

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2Toolbar(
        semanticLabel: 'Text formatting',
        items: [
          Fluent2ToolbarItem.toggle(
            icon: const Fluent2Icon(Fluent2Icons.textBold),
            label: 'Bold',
            checked: bold,
            onChanged: (on) => setState(() => bold = on),
          ),
          Fluent2ToolbarItem.toggle(
            icon: const Fluent2Icon(Fluent2Icons.textItalic),
            label: 'Italic',
            checked: italic,
            onChanged: (on) => setState(() => italic = on),
          ),
          Fluent2ToolbarItem.toggle(
            icon: const Fluent2Icon(Fluent2Icons.textUnderline),
            label: 'Underline',
            checked: underline,
            onChanged: (on) => setState(() => underline = on),
          ),
          const Fluent2ToolbarItem.divider(),
          Fluent2ToolbarItem.button(
            icon: const Fluent2Icon(Fluent2Icons.textClearFormatting),
            label: 'Clear formatting',
            showLabel: true,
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
