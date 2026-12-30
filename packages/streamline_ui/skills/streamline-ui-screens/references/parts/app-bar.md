# App bar: `StreamlineAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`StreamlineToolbar`](toolbar.md) for the tools that work on the content.
- [`StreamlineMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`StreamlineSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`StreamlineAppBar(…)`

- `Widget? title`: The page's name.
- `Widget? leading`: A button before the title; null shows a back button on a page that can go back.
- `List<Widget> actions = const []`: Buttons after the title.
- `bool automaticallyImplyLeading = true`: Whether it shows a back button when `leading` is null.
- `double titleSpacing = 20`: The space before the title when no button is there.

Used with it: [`StreamlineButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineAppBar(
        title: const Text('Notes'),
        actions: [
          StreamlineButton(
            small: true,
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
