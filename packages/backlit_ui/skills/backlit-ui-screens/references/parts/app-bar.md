# App bar: `BacklitAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`BacklitToolbar`](toolbar.md) for the tools that work on the content.
- [`BacklitMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`BacklitSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`BacklitAppBar(…)`

- `Widget? title`: The page's name.
- `Widget? leading`: A button before the title; null shows Back when the route can pop.
- `List<Widget> actions = const []`: Buttons at the end of the bar.
- `bool automaticallyImplyLeading = true`: Whether a Back button shows when the route can pop.

Used with it: [`BacklitButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitAppBar(
        title: const Text('Notes'),
        actions: [
          BacklitButton(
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
