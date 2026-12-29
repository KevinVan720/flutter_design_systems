# App bar: `PolariscopeAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`PolariscopeToolbar`](toolbar.md) for the tools that work on the content.
- [`PolariscopeMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`PolariscopeSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`PolariscopeAppBar(…)`

- `Widget? title`: The page's name.
- `Widget? leading`: A key before the title; null shows Back when the route can pop.
- `List<Widget> actions = const []`: Keys at the end of the bar.
- `bool automaticallyImplyLeading = true`: Whether a Back key shows when the route can pop.
- `double titleSpacing = 20`: The space before the title when nothing stands at the start: a page's own margin, so its name lines up with the page under it.

Used with it: [`PolariscopeButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeAppBar(
        title: const Text('Notes'),
        actions: [
          PolariscopeButton(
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
