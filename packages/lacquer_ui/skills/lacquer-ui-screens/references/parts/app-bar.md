# App bar: `LacquerAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`LacquerToolbar`](toolbar.md) for the tools that work on the content.
- [`LacquerMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`LacquerSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`LacquerAppBar(…)`

- `required Widget title`: The page's name.
- `VoidCallback? onBack`: What the back button does; null, none.
- `String? backLabel`: The back button's name to a screen reader; when null, the locale's (`RawWidgetsLocalizations.backButtonTooltip`).
- `bool closes = false`: Whether the back button closes (a cross) rather than goes back.
- `Widget? leading`: Something before the title, such as a logo.
- `List<Widget> actions = const []`: Buttons at its end.

Used with it: [`LacquerButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerAppBar(
        title: Text('Notes'),
        actions: [
          LacquerButton(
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
