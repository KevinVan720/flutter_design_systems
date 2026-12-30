# Search field: `TermTextField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`TermCombobox`](combobox.md) for one answer in a form, from a long list.
- [`TermCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`TermTextField(…)`

- `TextEditingController? controller`: The text; one given is the caller's to dispose.
- `FocusNode? focusNode`
- `String? labelText`: What the field is, cut into the top line and read as its name.
- `String? hintText`: Prompt shown before a query is entered.
- `String? helperText`: Help, cut into the bottom line.
- `String? errorText`: What is wrong with the value, cut into the bottom line in place of `helperText`; null while it is fine.
- `Widget? label`: The label as a widget, in place of `labelText`'s text: a `Text` is cut into the top line as `labelText` is; any other widget (an icon and text) stands in the line as laid out.
- `Widget? hint`: The hint as a widget, in place of `hintText`, dim while the field is empty.
- `Widget? helper`: The help as a widget, in place of `helperText`: a `Text` goes into the bottom line while it fits; any other widget stands under the frame.
- `Widget? error`: The error as a widget, in place of `errorText`: the field is in error while it is given, and it shows after the `✗` as `helper` does.
- `Widget? prompt`: A glyph or two before the input, dim: `Text('$')`, `Text('>')`, an icon.
- `ValueChanged<String>? onChanged`: Filters the titles as the query changes.
- `ValueChanged<String>? onSubmitted`: Called on Return, the field then giving up its focus.
- `VoidCallback? onEditingComplete`: Called on Return in place of giving up the focus: a field that keeps it after Return (a tag input's, a combobox's, an add-another field) takes Return here, with no `onSubmitted`.
- `bool enabled = true`: Whether it takes input.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden, each character written `*`.
- `bool autofocus = false`
- `bool autocorrect = true`: Whether the platform corrects spelling as you type.
- `TextInputType? keyboardType`: The keyboard a phone shows.
- `TextInputAction? textInputAction`: The action key a phone shows.
- `List<TextInputFormatter>? inputFormatters`: Rules each edit passes through.
- `Iterable<String>? autofillHints`: What autofill may put here.
- `TextDirection? textDirection`: The direction the text runs in, when not the app's: left to right for a path, a command or a config value in a right-to-left app.
- `int lines = 1`: The lines of text the frame holds: more than one makes it a text area, Return starting a new line.
- `int? maxLines`: The most lines the frame grows to: it is as high as its words from `lines` up to here, and scrolls from there on.
- `String? prefixText`: An add-on before the text typed, dim, ruled off from them: `https://`.
- `String? suffixText`: An add-on after the text typed, dim, ruled off from them: `.slipway.dev`, `MB`.
- `Widget? suffix`: A control at the end of the line, inside the frame: a ``show`` that reveals a password, a `[×]` that clears.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands dim after it, as a shell shows the command it remembers.
- `bool framed = true`: Whether it draws its own frame; false: its text alone on one line (the minimum tap target's height), for a part that frames them with more, as `TermTagInput` frames its tags and its text together.

`TermTextField.inline(…)`: A text field on one line, as a config file lays one out: the label, then the text typed in brackets, `name [ atlas-api ]`, the help or the error on the line under them. Also takes `int? labelCols`. Without `lines`, `maxLines`, `framed`.

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermTextField(
          prompt: Text('/'),
          labelText: 'Find a title',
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
