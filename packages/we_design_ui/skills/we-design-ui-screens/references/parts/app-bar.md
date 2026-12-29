# App bar: `WeAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`WeToolbar`](toolbar.md) for the tools that work on the content.
- [`WeMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`WeSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`WeAppBar(…)`

- `Widget? title`: The page's name.
- `Widget? leading`: What stands before it, in place of the button back.
- `List<Widget> actions = const []`: Buttons at its end.
- `bool automaticallyImplyLeading = true`: Whether a page that can be left gets a button back.
- `double maxWidth = wePageWidth`: How far its name and its buttons stand apart at most: as wide as what the page holds, in the middle of the bar. `double.infinity` puts them at the bar's ends.

Used with it: [`WeButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeAppBar(
        title: const Text('Notes'),
        actions: [
          WeButton.text(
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
