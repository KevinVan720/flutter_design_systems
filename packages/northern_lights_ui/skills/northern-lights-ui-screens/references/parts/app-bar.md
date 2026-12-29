# App bar: `AuroraAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`AuroraToolbar`](toolbar.md) for the tools that work on the content.
- [`AuroraMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`AuroraSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`AuroraAppBar(…)`

- `Widget? title`: The title of the page.
- `Widget? leading`: A button before the title. When null, a Back button shows if there is a page to go back to.
- `List<Widget> actions = const []`: Buttons at the end of the bar.
- `bool automaticallyImplyLeading = true`: Whether to show a Back button when there is a page to go back to.

Used with it: [`AuroraButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraAppBar(
        title: const Text('Notes'),
        actions: [
          AuroraButton(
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
