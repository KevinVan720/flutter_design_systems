# App bar: `MinimalAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`MinimalToolbar`](toolbar.md) for the tools that work on the content.
- [`MinimalMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`MinimalSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`MinimalAppBar(…)`

- `String? title`: Identifies the current screen.
- `String? subtitle`: A second text, such as a date or an id.
- `String? parent`: The page this one was opened from, shown before the title.
- `Widget? leading`: What stands before the title, in place of the back or close button.
- `List<Widget> actions = const <Widget>[]`: Widgets at the action end of the bar.
- `bool? large`: Whether the title is large; when null, on a first page only.
- `Widget? titleTrailing`: Something after a large title, such as a menu button.

Used with it: [`MinimalButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalAppBar(
        title: 'Notes',
        actions: [
          MinimalButton(
            child: Text('Save'),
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
