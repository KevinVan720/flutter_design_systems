# App bar: `CyberdeckAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`CyberdeckButtonGroup`](toolbar.md) for the tools that work on the content.
- [`CyberdeckMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`CyberdeckSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`CyberdeckAppBar(…)`

- `required Widget title`: The title.
- `Widget? leading`: What is at the start in place of the back button, such as a menu button or a logo.
- `VoidCallback? onBack`: Called when the back button is pressed; null shows none.
- `String? backLabel`: The name of the back button for a screen reader; null takes `RawWidgetsLocalizations.backButtonTooltip`, in the app's language.
- `List<Widget> actions = const []`: The buttons at the end.
- `Widget? subtitle`: A line below the title.
- `List<CyberdeckReadout> readouts = const []`: Values below the title, as a `CyberdeckStatusStrip`.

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
