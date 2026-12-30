# App bar: `KeycapAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`KeycapToolbar`](toolbar.md) for the tools that work on the content.
- [`KeycapMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`KeycapSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`KeycapAppBar(…)`

- `Widget? title`: The title of the page.
- `VoidCallback? onBack`: Called by the back button; null shows no back button.
- `Widget? leading`: A widget at the start, if there is no back button.
- `List<Widget> actions = const []`: Buttons at the end.
- `Widget? bottom`: A widget below the title, such as tabs or a search field.

Used with it: [`KeycapButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapAppBar(
        title: Text('Notes'),
        actions: [
          KeycapButton(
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
