# Toolbar: `StreamlineToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`StreamlineButtonGroup`](button-group.md) for two to four buttons.
- [`StreamlineMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`StreamlineAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`StreamlineToolbar(…)`

- `required List<Widget> children`: The bar's keys and groups, in reading order.
- `String? semanticLabel`: Names the toolbar for assistive technology.
- `Axis direction = Axis.horizontal`: Along a row, or down a column.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds a more key for the keys that do not fit; null: the row scrolls instead.
- `bool framed = true`: Whether the keys sit on an enamel plate.

## Its pieces

`StreamlineMenuEntry(…)`

- `required String label`: Its words.
- `Widget? labelWidget`: Its words as a widget, such as a `StreamlineSwap` that changes while the menu is open; a screen reader hears `label`.
- `VoidCallback? onPressed`: Called when chosen; null turns it off.
- `Widget? icon`: An icon before the words.
- `bool? checked`: Whether it is the choice in force: a check at its end, and a screen reader says so.
- `String? shortcut`: A keyboard shortcut shown after the words.
- `bool isDestructiveAction = false`: Whether the action destroys something.
- `List<StreamlineMenuEntry>? children`: A submenu's entries, for a `StreamlineMenuBar` or a `StreamlineContextMenu`; a `StreamlineMenu` opens none.

`StreamlineMenuEntry.divider(…)`: A line between groups of entries. Without `label`, `labelWidget`, `onPressed`, `icon`, `checked`, `shortcut`, `isDestructiveAction`, `children`.

`StreamlineToggleOption<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: Its name, engraved on its key.
- `Widget? icon`: An icon before the name.
- `bool enabled = true`: Whether it can be chosen.

`StreamlineToolbarDivider(…)`

- `Axis direction = Axis.horizontal`: The toolbar's direction: a line down a row, across a column.

Used with it: [`StreamlineButton`](button.md), [`StreamlineIcon`](instruments.md), [`StreamlineIconButton`](icon-button.md), [`StreamlineMenu`](menu.md), [`StreamlineToggleGroup`](toggle-group.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  static const _styles = [
    ('bold', 'Bold'),
    ('italic', 'Italic'),
    ('underline', 'Underline'),
  ];

  Set<String> styles = {};

  void toggle(String style) => setState(
    () => styles = styles.contains(style)
        ? ({...styles}..remove(style))
        : {...styles, style},
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      StreamlineToolbar(
        semanticLabel: 'Text formatting',
        // Where the keys do not fit (a phone, large text), the last fold
        // into a More key's menu.
        overflowBuilder: (context, hidden) => StreamlineMenu(
          semanticLabel: 'More formatting',
          entries: [
            if (hidden.contains(0))
              for (final (style, label) in _styles)
                StreamlineMenuEntry(
                  label: label,
                  icon: styles.contains(style)
                      ? const StreamlineIcon(StreamlineIcons.success)
                      : null,
                  onPressed: () => toggle(style),
                ),
            if (hidden.contains(2))
              StreamlineMenuEntry(
                label: 'Clear formatting',
                onPressed: styles.isEmpty ? null : () => setState(styles.clear),
              ),
          ],
          builder: (context, anchor) => StreamlineIconButton(
            icon: const StreamlineIcon(StreamlineIcons.more),
            semanticLabel: 'More formatting',
            flat: true,
            onPressed: anchor.toggle,
          ),
        ),
        children: [
          StreamlineToggleGroup<String>(
            semanticLabel: 'Style',
            options: [
              for (final (style, label) in _styles)
                StreamlineToggleOption(value: style, label: label),
            ],
            selected: styles,
            onSelectionChanged: (next) => setState(() => styles = next),
          ),
          const StreamlineToolbarDivider(),
          StreamlineButton(
            small: true,
            onPressed: styles.isEmpty ? null : () => setState(styles.clear),
            child: const Text('Clear formatting'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Pack the tent before Friday.',
        style: TextStyle(
          fontWeight: styles.contains('bold') ? FontWeight.w700 : null,
          fontStyle: styles.contains('italic') ? FontStyle.italic : null,
          decoration: styles.contains('underline')
              ? TextDecoration.underline
              : null,
        ),
      ),
    ],
  );
}
```
