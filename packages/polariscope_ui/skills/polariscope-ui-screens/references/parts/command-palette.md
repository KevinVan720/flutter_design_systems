# Command palette: `showPolariscopeCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`PolariscopeMenuBar`](menu-bar.md) for showing which commands there are.
- [`PolariscopeSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showPolariscopeCommandPalette(context, …)` gives `Future<void>`: Shows a `PolariscopeCommandPalette` of `commands` over the page, near its top; Escape or a press outside closes it.

- `BuildContext context`: A context under the app's navigator.
- `required List<PolariscopeCommand> commands`: The commands: each a `PolariscopeCommand` with a label and `onPressed`, an optional group, keywords and shortcut.
- `String? hintText`: The field's hint.

## Its pieces

`PolariscopeCommand(…)`

- `required String label`: Its words.
- `VoidCallback? onPressed`: What it does; null disables it.
- `Widget? icon`: An icon before the words.
- `String? group`: The heading it is listed under.
- `List<String> keywords = const []`: Other words that find it.
- `String? shortcut`: The keys that do it too, as words.

Used with it: [`PolariscopeButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeButton(
        onPressed: () => showPolariscopeCommandPalette(
          context,
          commands: [
            PolariscopeCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            PolariscopeCommand(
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
