# App bar: `NeumorphicAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`NeumorphicToolbar`](toolbar.md) for the tools that work on the content.
- [`NeumorphicMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`NeumorphicSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`NeumorphicAppBar(…)`

- `Widget? title`: Identifies the current screen.
- `Widget? subtitle`: A second text with the title.
- `Widget? leading`: A widget at the start; null shows the button from `autoLeading`.
- `List<Widget> actions = const []`: Widgets at the action end of the bar.

Used with it: [`NeumorphicButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicAppBar(
        title: Text('Notes'),
        actions: [
          NeumorphicButton(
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
