# Command palette: `TermCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`TermMenuBar`](menu-bar.md) for showing which commands there are.
- [`TermTextField`](search-field.md) for finding an item in a list.

## How it is made

`TermCommandPalette(…)`

- `required List<RawCommand> commands`: Searchable action names and callbacks.
- `ValueChanged<RawCommand>? onSelected`: Takes a chosen command; null runs its own `RawCommand.onPressed`.
- `String? hintText`: Prompt in the search field.
- `String? emptyText`: What it says when nothing matches.
- `String? title`: Cut into the frame's top line.
- `int maxLines = 10`: The most lines of results before they scroll.
- `TextEditingController? controller`: The query's text: the caller's to dispose; null: the palette's own.
- `FocusNode? focusNode`: The field's focus: the caller's to dispose; null: the palette's own.
- `bool autofocus = false`: Whether the field takes focus once built: true over a screen, false standing on a page.
- `bool raised = false`: Whether it stands over the screen: filled and shaded, as `showTermCommandPalette` shows it.

Used with it: [`TermButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermButton(
        label: Text('Commands'),
        onPressed: () => showTermCommandPalette(
          context: context,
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
