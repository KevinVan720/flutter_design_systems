# Search field: `ComicSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`ComicCombobox`](combobox.md) for one answer in a form, from a long list.
- [`ComicCommand`](command-palette.md) for finding a command by its name.
- [`ComicTextField`](text-field.md) for an answer that is kept.

## How it is made

`ComicSearchField(…)`

- `required String hintText`: Prompt shown before a query is entered.
- `TextEditingController? controller`: The caller's controller; otherwise this widget owns one.
- `ValueChanged<String>? onChanged`: Filters the titles as the query changes.
- `ValueChanged<String>? onSubmitted`: Receives keyboard submission.
- `String? clearLabel`: Overrides the localized clear action label.
- `String? name`: Accessible name, independent from the placeholder.
- `bool enabled = true`: Whether editing is available.
- `FocusNode? focusNode`: Caller-owned focus and initial focus request.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onEditingComplete`: Editor traversal and semantic decorator.
- `Widget Function(Widget)? decorate`: Wraps the editable input with application-specific content.

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicSearchField(
          name: 'Find a title',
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
