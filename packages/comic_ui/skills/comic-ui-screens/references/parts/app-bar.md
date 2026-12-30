# App bar: `ComicAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`ComicButtonGroup`](toolbar.md) for the tools that work on the content.
- [`ComicMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`ComicSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`ComicAppBar(…)`

- `Widget? title`: Identifies the current screen.
- `Widget? leading`: Something before the title, in place of the back button.
- `Widget? logo`: Something in place of the title, such as a `ComicGroupChip`.
- `List<Widget> actions = const []`: Widgets at the action end of the bar.

Used with it: [`ComicButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicAppBar(
        title: Text('Notes'),
        actions: [
          ComicButton(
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
