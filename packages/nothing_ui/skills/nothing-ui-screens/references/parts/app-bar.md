# App bar: `NothingAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`NothingToolbar`](toolbar.md) for the tools that work on the content.
- [`NothingMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`NothingSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`NothingAppBar(…)`

- `Widget? title`: The title.
- `Widget? leading`: What is before the title, in place of the back button.
- `List<Widget> actions = const []`: The buttons at the end.
- `bool automaticallyImplyLeading = true`: Whether it has a back button where one can go back.
- `double maxWidth = nothingPageWidth`: The largest distance between the title and the buttons: give it the width of the page's content.

Used with it: [`NothingButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingAppBar(
        title: const Text('Notes'),
        actions: [
          NothingButton(
            onPressed: () => setState(() => saved = true),
            child: const Text('Save'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}
```
