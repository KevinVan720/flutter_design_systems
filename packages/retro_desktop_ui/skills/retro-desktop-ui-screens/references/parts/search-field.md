# Search field: `RetroDesktopSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`RetroDesktopCombobox`](combobox.md) for one answer in a form, from a long list.
- [`RetroDesktopTextField`](text-field.md) for an answer that is kept.

## How it is made

`RetroDesktopSearchField(…)`

- `required String hintText`: Prompt shown before a query is entered.
- `Widget? hint`: The hint as a widget, drawn in its place; it wins over `hintText`.
- `TextEditingController? controller`
- `FocusNode? focusNode`
- `ValueChanged<String>? onChanged`: Filters the titles as the query changes.
- `ValueChanged<String>? onSubmitted`: Called when the user submits the entered text.
- `String? clearLabel`: Overrides the accessible label of the search clear action.
- `String? name`: The name identifying this item.
- `bool autofocus = false`: Whether this input requests focus when first mounted.
- `VoidCallback? onEditingComplete`: Called when the platform completes the editing operation.
- `String? errorText`: The validation error, when the value needs attention.
- `Widget? error`: The error as a widget, drawn under the box in its place and putting the field in its error state; it wins over `errorText`.
- `String? helperText`: Supporting text shown below the input.
- `Widget? helper`: The helper as a widget, drawn under the box in its place; it wins over `helperText`.
- `List<TextInputFormatter>? inputFormatters`: Input transformations applied before a value is accepted.
- `TextInputType? keyboardType`: The platform keyboard requested for this input.
- `TextInputAction textInputAction = TextInputAction.search`: The action offered by the platform keyboard.
- `bool enabled = true`: Whether the part accepts user interaction.

Used with it: [`RetroDesktopSurface`](page.md).

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopSearchField(hintText: 'Search titles', onChanged: filter),
          const SizedBox(height: 12),
          Text(
            matches.isEmpty ? 'No matching titles' : matches.join('\n'),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
```
