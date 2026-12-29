# Text field: `ClayTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`ClayTextArea`](text-area.md) for an answer of several lines.
- [`ClaySelect`](select.md) when the possible answers are known.
- [`ClaySearchField`](search-field.md) for finding something in a list.

## How it is made

`ClayTextField(…)`

- `TextEditingController? controller`: The text; the field makes its own when null.
- `FocusNode? focusNode`
- `String? labelText`: The label above the field.
- `Widget? label`: The label above the field, as a widget: a `Text` takes Clay lettering.
- `String? hintText`: A format or an example in the empty field; never the label.
- `Widget? hint`: The hint in the empty field, as a widget.
- `String? helperText`: Help under the field.
- `Widget? helper`: Help under the field, as a widget.
- `String? errorText`: What is wrong with the text, under the field in the danger text colour.
- `Widget? error`: What is wrong, as a widget, in the danger text colour; it replaces the help.
- `Widget? prefixIcon`: A glyph at the field's start (a search's lens).
- `Widget? suffix`: Something at the field's end, a unit most often: it ends `ClayMetrics.fieldInset` in, where the field's words would.
- `bool obscureText = false`: Whether the text is hidden (a password).
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the text is capitalised as they are typed.
- `Iterable<String>? autofillHints`: What autofill may put here.
- `List<TextInputFormatter>? inputFormatters`: Rules on what may be typed.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action key is pressed.
- `bool enabled = true`: Whether the field takes words.
- `bool readOnly = false`: Whether the text can be read and selected but not changed.
- `bool autofocus = false`
- `int? maxLines = 1`: The most lines it grows to; 1 for one line, null for any.
- `int? minLines`: The fewest lines it shows.
- `int? maxLength`: The most characters it takes; its count stands under it, on free text only (a number field takes its limit without a count).
- `String? suggestion`: The whole text as it could go on. The part after the caret shows dimmed.
- `String? semanticLabel`: What a screen reader calls the field, when not its `labelText`.

Used with it: [`ClayButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The draft heading below follows your changes and returns to Untitled when the field is empty.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayTextField(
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
import 'package:clay_ui/clay_ui.dart';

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
        ClayTextField(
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
import 'package:clay_ui/clay_ui.dart';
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
              child: ClayTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : ClayButton.text(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
