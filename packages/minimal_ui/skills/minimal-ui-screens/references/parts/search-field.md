# Search field: `MinimalSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`MinimalCombobox`](combobox.md) for one answer in a form, from a long list.
- [`MinimalCommand`](command-palette.md) for finding a command by its name.
- [`MinimalTextField`](text-field.md) for an answer that is kept.

## How it is made

`MinimalSearchField(…)`

- `String? hintText`: Prompt shown before a query is entered.
- `MinimalSearchPresentation presentation = MinimalSearchPresentation.inline`: Inline in a page, or in a bar with a Cancel.
- `TextEditingController? controller`: The query; null keeps its own.
- `ValueChanged<String>? onChanged`: Filters the titles as the query changes.
- `ValueChanged<String>? onSubmitted`: Reports the query when the keyboard's action is pressed; the field then gives up the focus.
- `VoidCallback? onEditingComplete`: Runs when the keyboard's action finishes editing, in place of the field's default, which gives up the focus.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool enabled = true`: Whether it can be used.
- `bool showCancel = false`: A Cancel beside the field while it has focus: clears, leaves the field and calls `onCancel`.
- `bool clearable = false`: Includes the action that clears a nonempty query.
- `VoidCallback? onCancel`: The toolbar's Cancel: it clears the query and gives up focus first.
- `ValueChanged<bool>? onFocusChange`: Reports when it gains or loses focus.
- `List<String> scopes = const <String>[]`: What the search runs over (`All`, `Open`, `Done`): two or more print a tab row under the field.
- `int scopeIndex = 0`: The scope chosen, of the scopes under the field.
- `ValueChanged<int>? onScopeChanged`: Reports the scope chosen.
- `String? shortcut`: The keys that summon search, printed as `MinimalKbd` caps (one per space-separated key) while the field is empty and unfocused: `/`, `⌘ K`, `Ctrl K`.

## Its pieces

`MinimalSearchPresentation`: `inline`, `toolbar`

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class FindTitle extends StatefulWidget {
  const FindTitle({super.key});

  @override
  State<FindTitle> createState() => _FindTitleState();
}

class _FindTitleState extends State<FindTitle> {
  static const titles = ['Field notes', 'Field guide', 'Travel diary'];
  String query = '';

  Iterable<String> get matches =>
      titles.where((title) => title.toLowerCase().contains(query));

  void filter(String value) =>
      setState(() => query = value.trim().toLowerCase());
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MinimalSearchField(
          clearable: true,
          hintText: 'Search titles',
          onChanged: filter,
        ),
        const SizedBox(height: 12),
        Text(
          matches.isEmpty ? 'No matching titles' : matches.join('\n'),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
```
