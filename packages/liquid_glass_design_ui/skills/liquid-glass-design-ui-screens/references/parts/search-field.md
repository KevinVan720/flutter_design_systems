# Search field: `GlassSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`GlassComboBox`](combobox.md) for one answer in a form, from a long list.
- [`showGlassCommandPalette`](command-palette.md) for finding a command by its name.
- [`GlassTextField`](text-field.md) for an answer that is kept.

## How it is made

`GlassSearchField(…)`

- `TextEditingController? controller`: The words searched for; the field keeps its own when null.
- `FocusNode? focusNode`
- `String? hintText`: Shown while it is empty.
- `ValueChanged<String>? onChanged`: Called on every change of the words.
- `ValueChanged<String>? onSubmitted`: Called by the keyboard's search key.
- `VoidCallback? onClose`: Called when the search ends: by the round button beside the field, or Escape.
- `String? closeLabel`: What a screen reader calls the round button.
- `String? clearLabel`: What a screen reader calls the button that clears the words.
- `bool enabled = true`: Whether it can be used; it is faint when not.
- `bool autofocus = false`
- `GlassKind kind = GlassKind.regular`: Regular or clear glass.
- `Brightness? brightness`: Light or dark; the platform's when null.
- `bool opened = false`: Whether it is built with its round button out already, as where it takes the place of a tab bar's search button that has opened into it.
- `double apart = 12`: How far its round button lies from the field.

## Its pieces

`GlassKind`: `regular`, `clear`, `sheet`

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassSearchField(hintText: 'Search titles', onChanged: filter),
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
