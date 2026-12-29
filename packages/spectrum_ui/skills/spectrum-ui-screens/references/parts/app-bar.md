# App bar: `SpectrumAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`SpectrumToolbar`](toolbar.md) for the tools that work on the content.
- [`SpectrumMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`SpectrumSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`SpectrumAppBar(…)`

- `Widget? title`: The title of the page.
- `Widget? leading`: A button before the title. When null, a Back button shows if there is a page to go back to.
- `List<Widget> actions = const []`: Buttons at the end of the bar.
- `bool automaticallyImplyLeading = true`: Whether to show a Back button when there is a page to go back to.
- `double maxWidth = spectrumPageWidth`: How far its name and its buttons stand apart at most: as wide as what the page holds, in the middle of the bar.

Used with it: [`SpectrumButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumAppBar(
        title: const Text('Notes'),
        actions: [
          SpectrumButton(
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
