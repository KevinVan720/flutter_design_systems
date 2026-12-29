# App bar: `KeycapAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`KeycapToolbar`](toolbar.md) for the tools that work on the content.
- [`KeycapMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`KeycapSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`KeycapAppBar(…)`

- `Widget? title`: The page's name.
- `VoidCallback? onBack`: Called by the back key; shows one when given.
- `Widget? leading`: A key at the bar's start, when there is no back key.
- `List<Widget> actions = const []`: Keys at the bar's end.
- `Widget? bottom`: A row under the bar (a tab bar, a search field).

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
