# App bar: `TermTopBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`TermToolbar`](toolbar.md) for the tools that work on the content.
- [`TermMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`TermSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`TermTopBar(…)`

- `Widget? leading`: What is before the title, usually a back button.
- `required Widget title`: Identifies the current screen.
- `Widget? subtitle`: A second text after the title, such as a path.
- `List<Widget> actions = const []`: Widgets at the action end of the bar.

Used with it: [`TermButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermTopBar(
        title: Text('Notes'),
        actions: [
          TermButton(
            label: Text('Save'),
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
