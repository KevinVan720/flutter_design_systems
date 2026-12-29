# Command palette: `NeumorphicCommand`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`NeumorphicMenuBar`](menu-bar.md) for showing which commands there are.
- [`NeumorphicSearchField`](search-field.md) for finding an item in a list.

## How it is made

`NeumorphicCommand(…)`

- `required List<RawCommand> commands`: Searchable action names and callbacks.
- `ValueChanged<RawCommand>? onRun`: Called with the command run, after its own `onRun`.
- `String? hintText`: Prompt in the search field.
- `double maxHeight = 360`: The tallest the result list grows before it scrolls.
- `bool autofocus = false`: Whether its field takes focus once built.
- `FocusNode? focusNode`: The search field's keyboard focus; its own when null.

Used with it: [`NeumorphicButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicButton(
        child: Text('Commands'),
        onPressed: () => showNeumorphicCommand(
          context,
          commands: [
            RawCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            RawCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
```
