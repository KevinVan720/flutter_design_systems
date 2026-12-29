# App bar: `CyberdeckAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`CyberdeckButtonGroup`](toolbar.md) for the tools that work on the content.
- [`CyberdeckMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`CyberdeckSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`CyberdeckAppBar(…)`

- `required Widget title`: The page's name.
- `Widget? leading`: At the bar's start, in place of the back button (`onBack` is then not shown) and the masthead bar: an icon button, a logo.
- `VoidCallback? onBack`: Called by the back button; null for a page with none.
- `String? backLabel`: What a screen reader calls the back button.
- `List<Widget> actions = const []`: Icon buttons at the bar's end.
- `Widget? subtitle`: A line under the title, in the read-out typeface (a count, a code).
- `List<CyberdeckReadout> readouts = const []`: Structured telemetry cells shown in the bar's `CyberdeckStatusStrip`.

Used with it: [`CyberdeckButton`](button.md), [`CyberdeckReadout`](page.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckAppBar(
        title: Text('Notes'),
        actions: [
          CyberdeckButton(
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
