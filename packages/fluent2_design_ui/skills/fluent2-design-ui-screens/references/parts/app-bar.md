# App bar: `Fluent2AppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`Fluent2Toolbar`](toolbar.md) for the tools that work on the content.
- [`Fluent2SectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`Fluent2AppBar(…)`

- `Widget? title`: Identifies the current screen.
- `Widget? caption`: The quiet line over a root's title (the workspace, the month).
- `Widget? leading`: Replaces the route's own exit; leave null.
- `String? backLabel`: Where back goes, as the crumb and the back button name it.
- `List<Widget> actions = const []`: Widgets at the action end of the bar.
- `Key? bellKey`: The walkthrough keys set on the account's bell and avatar.
- `Key? avatarKey`: The account avatar's key, for tests and tours.

Used with it: [`Fluent2Button`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2AppBar(
        title: Text('Notes'),
        actions: [
          Fluent2Button(
            onPressed: () => setState(() => saved = true),
            child: Text('Save'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}
```
