# App bar: `CarbonAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`CarbonToolbar`](toolbar.md) for the tools that work on the content.
- [`CarbonMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`CarbonSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`CarbonAppBar(…)`

- `Widget? title`: The title, usually a `Text`, on one line.
- `VoidCallback? onBack`: Called by the back button; null for a bar without one.
- `Widget? leading`: Something at the start, when there is no `onBack`.
- `List<Widget> actions = const []`: Buttons at the end.
- `Widget? bottom`: Something below the bar, such as tabs or a search field.

Used with it: [`CarbonButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonAppBar(
        title: Text('Notes'),
        actions: [
          CarbonButton(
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
