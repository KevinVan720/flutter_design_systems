# App bar: `HologramAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`HologramToolbar`](toolbar.md) for the tools that work on the content.
- [`HologramMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`HologramSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`HologramAppBar(…)`

- `Widget? title`: The page's name, on one line.
- `Widget? leading`: What stands at the start, in place of the back key.
- `List<Widget> actions = const []`: The page's keys, at the end.
- `bool automaticallyImplyLeading = true`: Whether a pushed page gets a back key when `leading` is null.

Used with it: [`HologramButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramAppBar(
        title: const Text('Notes'),
        actions: [
          HologramButton(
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
