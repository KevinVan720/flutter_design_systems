# App bar: `ClayTopBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`ClayButtonGroup`](toolbar.md) for the tools that work on the content.
- [`ClayMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`ClaySectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`ClayTopBar(…)`

- `required Widget title`: The title.
- `VoidCallback? onBack`: Called by the back button; null shows none, unless you set `leading`.
- `Widget? leading`: A widget at the start, in place of the back button.
- `List<Widget> actions = const []`: Buttons at the end, usually `ClayIconButton`s.
- `bool large = false`: Whether the title is below the bar in a larger size, for the first page of a destination.
- `Widget? bottom`: A widget below the title, such as a search field or tabs.

Used with it: [`ClayButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayTopBar(
        title: Text('Notes'),
        actions: [
          ClayButton(
            child: Text('Save'),
            onPressed: () => setState(() => saved = true),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}
```
