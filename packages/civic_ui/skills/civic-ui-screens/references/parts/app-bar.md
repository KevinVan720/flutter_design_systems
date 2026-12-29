# App bar: `CivicTopBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`CivicToolbar`](toolbar.md) for the tools that work on the content.
- [`CivicSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`CivicTopBar(…)`

- `required Widget title`: Identifies the current screen.
- `Widget? emblem`: A mark before the title: the body's own, never a borrowed one.
- `Widget? leading`: What stands before everything: the way back (`autoLeading`) or a menu button.
- `List<Widget> actions = const []`: Widgets at the action end of the bar.
- `VoidCallback? onTitlePressed`: Called by a press on the title; null leaves it words.

Used with it: [`CivicButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:civic_ui/civic_ui.dart';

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
      CivicTopBar(
        title: Text('Notes'),
        actions: [
          CivicButton(
            expand: false,
            onPressed: () => setState(() => saved = true),
            child: Text('Save'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}
```
