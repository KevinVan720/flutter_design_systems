# Menu bar: `BacklitMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`BacklitMenu`](menu.md) for the commands of one thing.
- [`BacklitToolbar`](toolbar.md) for the few tools people need all the time.
- [`showBacklitCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`BacklitMenuBar(…)`

- `required List<RawMenuEntry> menus`: The bar's menus: each a `BacklitMenuEntry` whose `children` are its items.
- `String? semanticLabel`: Names the bar for a screen reader.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitMenuBar(
          menus: [
            BacklitMenuEntry(
              label: 'Edit',
              children: [
                BacklitMenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                BacklitMenuEntry(
                  label: 'Clear review',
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
