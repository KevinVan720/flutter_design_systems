# Command palette: `ComicCommand`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`ComicMenuBar`](menu-bar.md) for showing which commands there are.
- [`ComicSearchField`](search-field.md) for finding an item in a list.

## How it is made

`ComicCommand(…)`

- `required List<RawCommand> commands`: Searchable action names and callbacks.
- `String? hintText`: Prompt in the search field.
- `String? semanticLabel`: What a screen reader calls the field and its results.
- `ValueChanged<RawCommand>? onRun`: Runs a chosen command; null runs its own `onPressed`.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The field's focus node, if any; the palette makes its own when null.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `double maxHeight = 320`: The results' greatest height before they scroll.

Used with it: [`ComicButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicButton(
        child: Text('Commands'),
        onPressed: () => showComicCommand(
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
