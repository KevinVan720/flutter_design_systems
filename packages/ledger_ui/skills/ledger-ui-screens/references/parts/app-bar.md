# App bar: `LedgerTopBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`LedgerToolbar`](toolbar.md) for the tools that work on the content.
- [`LedgerHead`](section-header.md) for the name of one part of a page.

## How it is made

`LedgerTopBar(…)`

- `Widget? title`: Identifies the current screen.
- `Widget? titleItalic`: Text set in the italic after the `title`, a space between.
- `Widget? meta`: The masthead's line over the title (a tab's date), set in capitals.
- `Widget? leading`: Replaces the route's own exit; leave null.
- `String? backLabel`: Where back goes, as the crumb and the back button name it (Home, Spending).
- `List<Widget> actions = const []`: Widgets at the action end of the bar.
- `Key? bellKey`: The walkthrough keys set on the account's bell and avatar where the bar draws them (the phone's top bar on a tab's page; the desktop's masthead draws the bell).
- `Key? avatarKey`: The walkthrough key set on the avatar.
- `Widget? heading`: A control standing in the masthead's title place, in place of the `title`'s text: Spending's month bar (`.monthbar`, the way to earlier months, the month opening its menu, the way to the next), the page's own part.

Used with it: [`LedgerButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});
  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      LedgerTopBar(
        title: Text('Notes'),
        actions: [
          LedgerButton(
            Text('Save'),
            onPressed: () => setState(() => saved = true),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}
```
