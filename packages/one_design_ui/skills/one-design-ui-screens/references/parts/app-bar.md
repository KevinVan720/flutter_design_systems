# App bar: `OneAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`OneToolbar`](toolbar.md) for the tools that work on the content.
- [`OneMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`OneSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`OneAppBar(…)`

- `Widget? title`: The title of the page.
- `Widget? leading`: A button before the title. When null, a Back button shows if there is a page to go back to.
- `List<Widget> actions = const []`: Buttons at the end of the bar.
- `bool automaticallyImplyLeading = true`: Whether to show a Back button when there is a page to go back to.
- `bool isOverPage = false`: Whether the page has scrolled under it: its buttons get a face then, and the name goes.
- `double? maxWidth`: How wide the page's content is at most: in a wide window the name and the buttons keep to its sides.

Used with it: [`OneButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
      OneAppBar(
        title: const Text('Notes'),
        actions: [
          OneButton(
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
