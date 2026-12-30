# App bar: `RetroDesktopAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`RetroDesktopToolbar`](toolbar.md) for the tools that work on the content.
- [`RetroDesktopMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`RetroDesktopSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`RetroDesktopAppBar(…)`

- `Widget? title`: Identifies the current screen.
- `Widget? subtitle`: A second text about the page, below the title.
- `Widget? leading`: What is before the title; null shows the back button where one can go back.
- `List<Widget> actions = const []`: Widgets at the action end of the bar.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});
  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopAppBar(
          title: Text('Notes'),
          actions: [
            RetroDesktopButton(
              Text('Save'),
              onPressed: () => setState(() => saved = true),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(saved ? 'Saved' : 'Unsaved'),
      ],
    ),
  );
}
```
