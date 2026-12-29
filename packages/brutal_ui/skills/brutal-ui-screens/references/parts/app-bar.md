# App bar: `BrutalAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`BrutalButtonGroup`](toolbar.md) for the tools that work on the content.
- [`BrutalMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`BrutalSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`BrutalAppBar(…)`

- `required Widget title`: Identifies the current screen.
- `VoidCallback? onBack`: Called by the back cell; null: no back cell.
- `Widget? leading`: The start cell in place of the back cell, usually `autoLeading`'s; it stands in a square cell on the bar's rule.
- `List<Widget> actions = const []`: Widgets at the action end of the bar.
- `bool large = false`: Whether the title stands in the headline type: a top-level screen's.

Used with it: [`BrutalButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalAppBar(
        title: Text('Notes'),
        actions: [
          BrutalButton(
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
