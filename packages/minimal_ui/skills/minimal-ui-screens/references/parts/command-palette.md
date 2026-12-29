# Command palette: `MinimalCommand`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`MinimalMenuBar`](menu-bar.md) for showing which commands there are.
- [`MinimalSearchField`](search-field.md) for finding an item in a list.

## How it is made

`MinimalCommand(…)`

- `required List<MinimalCommandItem> actions`: Searchable action names and callbacks.
- `ValueChanged<MinimalCommandItem>? onSelected`: The chosen action.
- `String? hintText`: Prompt in the search field.
- `String initialQuery = ''`: The search the palette opens with.
- `bool autofocus = true`: Focus the search field at once, so typing filters and the arrow keys move the highlight.
- `FocusNode? focusNode`: The search field's focus, when the app moves it.
- `Widget? emptyTitle`: The empty state's title when nothing matches.

`MinimalCommand.show(context, …)` gives `Future<MinimalCommandItem?>`: Present the palette in a card over the whole app, a third of the way down, on a dimmed page.

- `BuildContext context`
- `required List<MinimalCommandItem> actions`: Searchable action names and callbacks.
- `String? title`
- `String? subtitle`
- `String? hintText`: Prompt in the search field.
- `Widget? emptyTitle`

## Its pieces

`MinimalCommandItem(label, …)`

- `String label`: What the command says, and what a query matches first.
- `Widget? icon`: A glyph before the label.
- `String? group`: The heading the action is listed under; actions keep the order their groups first appear in.
- `String? detail`: A quiet second word after the label (`HAB-4`, `Morning`).
- `String? shortcut`: The action's shortcut as a chord of space-separated keys (`'⌘ K'`, `'G T'`), printed as caps by `MinimalKbd.chord` — the same shape a `MinimalMenuItem` and a `MinimalSearchField` take.
- `List<String> keywords = const <String>[]`: More words a search matches the action by.
- `VoidCallback? onSelected`: What choosing the action does; null lists it disabled.

Used with it: [`MinimalButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalButton(
        child: Text('Commands'),
        onPressed: () => MinimalCommand.show(
          context,
          actions: [
            MinimalCommandItem(
              'Review note',
              onSelected: () => setState(() => reviewed = true),
            ),
            MinimalCommandItem(
              'Reset note',
              onSelected: () => setState(() => reviewed = false),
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
