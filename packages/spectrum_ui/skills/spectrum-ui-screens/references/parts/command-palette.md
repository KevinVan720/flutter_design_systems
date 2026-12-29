# Command palette: `showSpectrumCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`SpectrumMenuBar`](menu-bar.md) for showing which commands there are.
- [`SpectrumSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showSpectrumCommandPalette(context, …)` gives `Future<void>`: Opens a `SpectrumCommandPalette` over the page, above the on-screen keyboard.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<SpectrumCommand> commands`: The commands. Each `SpectrumCommand` has a label and `onPressed`, and can have a group, keywords and a shortcut.
- `String? hintText`: The hint in the search field.

## Its pieces

`SpectrumCommand(…)`

- `required String label`: Its words.
- `required VoidCallback? onPressed`: What it does; null turns it off.
- `Widget? icon`: An icon before its words.
- `String? group`: The heading it stands under.
- `List<String> keywords = const []`: Other words that find it.
- `String? shortcut`: The keys that do the same, shown at the row's end.

Used with it: [`SpectrumButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class FindCommand extends StatefulWidget {
  const FindCommand({super.key});
  @override
  State<FindCommand> createState() => _FindCommandState();
}

class _FindCommandState extends State<FindCommand> {
  bool reviewed = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SpectrumButton(
        onPressed: () => showSpectrumCommandPalette(
          context,
          commands: [
            SpectrumCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            SpectrumCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
        child: const Text('Commands'),
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
```
