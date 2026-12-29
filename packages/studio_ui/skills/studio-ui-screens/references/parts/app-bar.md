# App bar: `StudioAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`StudioToolbar`](toolbar.md) for the tools that work on the content.
- [`StudioMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`StudioSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`StudioAppBar(…)`

- `Widget? title`: Identifies the current screen.
- `Widget? leading`: What stands at its start in place of the back key.
- `List<Widget> actions = const []`: Widgets at the action end of the bar.
- `Widget? bottom`: What stands under the title: a `StudioTabBar`.
- `bool automaticallyImplyLeading = true`: Whether a pushed page gets a back key (a sheet a close key) when `leading` is null.

Used with it: [`StudioButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioAppBar(
        title: Text('Notes'),
        actions: [
          StudioButton(
            Text('Save'),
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
