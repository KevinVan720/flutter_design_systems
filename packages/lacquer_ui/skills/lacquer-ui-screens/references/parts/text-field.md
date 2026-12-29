# Text field: `LacquerTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`LacquerTextArea`](text-area.md) for an answer of several lines.
- [`LacquerSelect`](select.md) when the possible answers are known.
- [`LacquerSearchField`](search-field.md) for finding something in a list.

## How it is made

`LacquerTextField(…)`

- `TextEditingController? controller`: Its text; the field makes its own when null.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `String? labelText`: What it asks for, over it.
- `String? hintText`: Text shown while it is empty.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it; the seal sits at its end.
- `Widget? label`: The label, any widget, in place of `labelText`; a screen reader hears its `Text`'s text.
- `Widget? hint`: Shown while it is empty, any widget, in place of `hintText`.
- `Widget? helper`: Help under it, any widget, in place of `helperText`.
- `Widget? error`: What is wrong under it, any widget, in place of `errorText`; the seal stands at its end.
- `String? semanticLabel`: Its name to a screen reader, when there is no `labelText`.
- `bool enabled = true`: Whether it takes input.
- `bool readOnly = false`: Whether its text can be read and copied but not changed.
- `bool obscureText = false`: Whether its text is hidden (a password).
- `bool autofocus = false`: Requests focus when the control first appears.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalises.
- `Iterable<String>? autofillHints`: What autofill may put in it.
- `List<TextInputFormatter>? inputFormatters`: What its input passes through.
- `ValueChanged<String>? onChanged`: Called as its text change.
- `ValueChanged<String>? onSubmitted`: Called on the keyboard's action key.
- `VoidCallback? onEditingComplete`: Called when editing ends.
- `FormFieldValidator<String>? validator`: In a `RawForm`: what is wrong with its text, or null.
- `FormFieldSetter<String>? onSaved`: In a `RawForm`: called with its text when the form saves.
- `AutovalidateMode? autovalidateMode`: In a `RawForm`: when it checks itself.
- `int? maxLines = 1`: Its most lines; null grows without end.
- `int? minLines`: Its fewest lines.
- `String? suggestion`: The whole text as it could go on. The part after the caret shows dimmed.
- `Widget? leading`: An icon at its start.
- `Widget? trailing`: An icon or a button at its end.

Used with it: [`LacquerButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The draft heading below follows your changes and returns to Untitled when the field is empty.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerTextField(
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
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerTextField(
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
import 'package:lacquer_ui/lacquer_ui.dart';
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
              child: LacquerTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : LacquerButton.text(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
