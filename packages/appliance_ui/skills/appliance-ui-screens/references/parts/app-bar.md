# App bar: `ApplianceAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`ApplianceToolbar`](toolbar.md) for the tools that work on the content.
- [`ApplianceMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`ApplianceSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`ApplianceAppBar(…)`

- `Widget? title`: The title: a `Text` or any widget, as a logo or a search field.
- `VoidCallback? onBack`: Called by the back button; null shows no back button.
- `Widget? leading`: A widget at the start in place of the back button.
- `List<Widget> actions = const []`: The buttons at the end, as `ApplianceIconButton`s.
- `Widget? bottom`: A widget below the title, as a search field or a segmented button.

Used with it: [`ApplianceButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceAppBar(
        title: Text('Notes'),
        actions: [
          ApplianceButton(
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
