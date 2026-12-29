# Menu bar: `MinimalMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`MinimalMenu`](menu.md) for the commands of one thing.
- [`MinimalToolbar`](toolbar.md) for the few tools people need all the time.
- [`MinimalCommand`](command-palette.md) for finding a command by its name.

## How it is made

`MinimalMenuBar(…)`

- `required List<MinimalMenuEntry> menus`: Top-level menus and their ordered commands.
- `String? semanticLabel`: What a screen reader calls the bar.

## Its pieces

`MinimalMenuEntry(label, …)`

- `String label`: Its text.
- `VoidCallback? onPressed`: What the command does, once its menus closed; null disables a command, as a menu with no `children` is disabled.
- `List<MinimalMenuEntry>? children`: The menu or submenu it opens; null: a command.
- `Widget? icon`: A 16 px glyph before the text.
- `MenuSerializableShortcut? shortcut`: The keys that run it, printed as key caps at the end in the platform's order and the reader's words (`⌘ S` on a Mac, `Ctrl S` elsewhere; ui_core's `rawShortcutKeys`): a hint, not a binding.
- `bool? checked`: The check of an item that toggles; null: none.
- `bool isDestructiveAction = false`: Whether the command destroys something (Delete, Remove): its text and glyph stand in the destructive colour.

`MinimalMenuEntry.divider(…)`: A hairline between groups of items. Without `label`, `onPressed`, `children`, `icon`, `shortcut`, `checked`, `isDestructiveAction`.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class EditNote extends StatefulWidget {
  const EditNote({super.key});
  @override
  State<EditNote> createState() => _EditNoteState();
}

class _EditNoteState extends State<EditNote> {
  bool reviewed = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 460),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MinimalMenuBar(
          menus: [
            MinimalMenuEntry(
              'Edit',
              children: [
                MinimalMenuEntry(
                  'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                MinimalMenuEntry(
                  'Clear review',
                  onPressed: () => setState(() => reviewed = false),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(reviewed ? 'Reviewed' : 'Draft'),
      ],
    ),
  );
}
```
