# Text field: `TermTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`TermSelect`](select.md) when the possible answers are known.

## How it is made

`TermTextField(…)`

- `TextEditingController? controller`: The text; one given is the caller's to dispose.
- `FocusNode? focusNode`
- `String? labelText`: Visible name of the editable field.
- `String? hintText`: The dim text shown while the field is empty.
- `String? helperText`: Help, cut into the bottom line.
- `String? errorText`: What is wrong with the value, cut into the bottom line in place of `helperText`; null while it is fine.
- `Widget? label`: The label as a widget, in place of `labelText`'s text: a `Text` is cut into the top line as `labelText` is; any other widget (an icon and text) stands in the line as laid out.
- `Widget? hint`: The hint as a widget, in place of `hintText`, dim while the field is empty.
- `Widget? helper`: The help as a widget, in place of `helperText`: a `Text` goes into the bottom line while it fits; any other widget stands under the frame.
- `Widget? error`: The error as a widget, in place of `errorText`: the field is in error while it is given, and it shows after the `✗` as `helper` does.
- `Widget? prompt`: A glyph or two before the input, dim: `Text('$')`, `Text('>')`, an icon.
- `ValueChanged<String>? onChanged`: Updates the draft heading after each edit.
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
- `String? suggestion`: The whole text as it could go on. The part after the caret shows dimmed.
- `bool framed = true`: Whether it draws its own frame; false: its text alone on one line (the minimum tap target's height), for a part that frames them with more, as `TermTagInput` frames its tags and its text together.

`TermTextField.inline(…)`: A text field on one line, as a config file lays one out: the label, then the text typed in brackets, `name [ atlas-api ]`, the help or the error on the line under them. Also takes `int? labelCols`. Without `lines`, `maxLines`, `framed`.

Used with it: [`TermButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The draft heading below follows your changes and returns to Untitled when the field is empty.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class NameDraft extends StatefulWidget {
  const NameDraft({super.key});

  @override
  State<NameDraft> createState() => _NameDraftState();
}

class _NameDraftState extends State<NameDraft> {
  String title = '';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermTextField(
          labelText: 'Draft title',
          onChanged: (value) => setState(() => title = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(
          title.isEmpty ? 'Untitled' : title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
```

## Take a suggestion

Type T, S or C. The rest of a sentence shows dimmed after the caret: Tab takes all of it, Alt or Ctrl with the arrow key takes a word, and Escape hides it. By touch, press the small button beside the words.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class TakeSuggestion extends StatefulWidget {
  const TakeSuggestion({super.key});
  @override
  State<TakeSuggestion> createState() => _TakeSuggestionState();
}

class _TakeSuggestionState extends State<TakeSuggestion> {
  static const phrases = [
    'Thank you for your help',
    'See you on Monday',
    'Could you send me the file?',
  ];

  String text = '';

  // The whole sentence, not only the rest of it.
  String? get suggestion => text.isEmpty
      ? null
      : phrases.where((phrase) => phrase.startsWith(text)).firstOrNull;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermTextField(
          labelText: 'Reply',
          hintText: 'Type T, S or C',
          suggestion: suggestion,
          onChanged: (value) => setState(() => text = value),
        ),
        const SizedBox(height: 12),
        Text(text.isEmpty ? 'No reply yet' : text),
      ],
    ),
  );
}
```

## Edit in place

Choose the project name and it turns into a field. Enter or leaving the field saves, and Escape puts the old name back. The field and the button are ordinary ones; the example shows how to swap them.

```dart
import 'package:terminal_ui/terminal_ui.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;

class EditInPlace extends StatefulWidget {
  const EditInPlace({super.key});
  @override
  State<EditInPlace> createState() => _EditInPlaceState();
}

class _EditInPlaceState extends State<EditInPlace> {
  final words = TextEditingController();
  var name = 'City birds';
  var editing = false;
  var edited = false;

  void edit() {
    words.value = TextEditingValue(
      text: name,
      selection: TextSelection(baseOffset: 0, extentOffset: name.length),
    );
    setState(() => editing = edited = true);
  }

  void close({required bool save}) {
    if (!editing) return;
    final next = words.text.trim();
    setState(() {
      editing = false;
      if (save && next.isNotEmpty) name = next;
    });
  }

  @override
  void dispose() {
    words.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: editing
        ? CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): () =>
                  close(save: false),
            },
            // Leaving the field saves too.
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onFocusChange: (inside) {
                if (!inside) close(save: true);
              },
              child: TermTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : TermButton(
            autofocus: edited,
            label: Text(name, semanticsLabel: 'Rename $name'),
            onPressed: edit,
          ),
  );
}
```
