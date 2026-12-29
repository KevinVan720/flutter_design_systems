# App bar: `GlossTopBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`GlossButtonGroup`](toolbar.md) for the tools that work on the content.
- [`GlossMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`GlossSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`GlossTopBar(…)`

- `double? maxTextScale = 1.5`: Largest text scale in this bar.
- `required Widget title`: Identifies the current screen.
- `VoidCallback? onBack`: Called by the back bead; none shows when null.
- `Widget? leading`: The bead at the bar's start in place of the back bead, usually `autoLeading`'s.
- `List<Widget> actions = const []`: Widgets at the action end of the bar.
- `bool large = false`: Whether the title stands large under the bar (a place's first page); on a sidebar's width it stays in the strip.
- `Widget? bottom`: Something under the title, on the bar: a search field, tabs.

Used with it: [`GlossButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossTopBar(
        title: Text('Notes'),
        actions: [
          GlossButton(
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
