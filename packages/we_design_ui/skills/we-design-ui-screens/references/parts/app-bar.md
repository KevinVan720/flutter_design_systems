# App bar: `WeAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`WeToolbar`](toolbar.md) for the tools that work on the content.
- [`WeMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`WeSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`WeAppBar(…)`

- `Widget? title`: The title of the page.
- `Widget? leading`: Something before the title, instead of the back button.
- `List<Widget> actions = const []`: Buttons at the end.
- `bool automaticallyImplyLeading = true`: Whether it has a back button when there is a page to go back to.
- `double maxWidth = wePageWidth`: The greatest width of its content, which should be that of the page.

Used with it: [`WeButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeAppBar(
        title: const Text('Notes'),
        actions: [
          WeButton.text(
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
