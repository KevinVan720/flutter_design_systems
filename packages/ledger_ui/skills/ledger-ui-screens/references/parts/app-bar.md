# App bar: `LedgerTopBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`LedgerToolbar`](toolbar.md) for the tools that work on the content.
- [`LedgerHead`](section-header.md) for the name of one part of a page.

## How it is made

`LedgerTopBar(…)`

- `Widget? title`: Identifies the current screen.
- `Widget? titleItalic`: A word after `title`, in italics.
- `Widget? meta`: The line above the title, such as a date; it is shown in capitals.
- `Widget? leading`: What is in place of the back button; null shows the right one.
- `String? backLabel`: Where back leads, for the back button.
- `List<Widget> actions = const []`: Widgets at the action end of the bar.
- `Key? bellKey`: The key of the bell.
- `Key? avatarKey`: The key of the avatar.
- `Widget? heading`: What is in place of `title` in the page header, such as a button that picks a month.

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
