# App bar: `PixelAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`PixelToolbar`](toolbar.md) for the tools that work on the content.
- [`PixelMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`PixelSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`PixelAppBar(…)`

- `Widget? title`: The page's name.
- `Widget? leading`: A key at its start; the back key on a pushed page when null.
- `List<Widget> actions = const []`: Keys at the bar's end.
- `bool automaticallyImplyLeading = true`: Whether a pushed page gets a back key of its own.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelAppBar(
        title: const Text('Notes'),
        actions: [
          PixelButton(
            onPressed: () => setState(() => saved = true),
            child: const Text('Save'),
          ),
        ],
      ),
      const PixelGapY(6),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}
```
