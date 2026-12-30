# Text field: `Fluent2TextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`Fluent2TextArea`](text-area.md) for an answer of several lines.
- [`Fluent2Select`](select.md) when the possible answers are known.
- [`Fluent2SearchBox`](search-field.md) for finding something in a list.

## How it is made

`Fluent2TextField(…)`

- `String? semanticLabel`: Optional spoken name. The surrounding Fluent2FormField supplies the visible and spoken label here.
- `String? value`: The text, when the page owns it.
- `ValueChanged<String>? onChanged`: Updates the draft heading after each edit.
- `ValueChanged<String>? onSubmitted`
- `TextEditingController? controller`
- `FocusNode? focusNode`
- `String? hintText`: What the empty field says, in the fourth text colour.
- `String? suggestion`: The whole text as it could go on. The part after the caret shows dimmed.
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in its place in the placeholder's type and text colour; `hintText` (or a `Text`'s words) still names the field to a screen reader.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`
- `Fluent2InputSize size = Fluent2InputSize.medium`: Fluent's `size`: how large it is drawn.
- `Widget? prefixIcon`: A glyph before the text (a search, a mail, a person).
- `Widget? suffixIcon`: A glyph after the text (a unit's mark, a lock).
- `Widget? trailing`: A control at the field's end (a transparent small button).
- `bool password = false`: Hide the text, with the reveal button at the end.
- `bool invalid = false`: Draw the error stroke (`paletteRedBorder2`) while not focused.
- `bool readOnly = false`: Whether its value can be read and selected but not changed.
- `TextInputType? keyboardType`: The keyboard the platform shows for it; null is the text keyboard.
- `TextInputAction? textInputAction`: The keyboard's action button; null is the platform's choice.
- `List<TextInputFormatter>? inputFormatters`: Formatters that check and shape the text as they are typed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool obscureText = false`: Whether to obscure the text.
- `String? validationMessage`: A validation message under the field, which also draws the error stroke; inside a `Fluent2FormField` the field's own message stands instead.
- `Widget? validation`: `validationMessage` as a widget of the app's own, drawn in its place in the message's type and text colour; a `Text`'s words are what a screen reader hears.

## Its pieces

`Fluent2ButtonAppearance`: `secondary`, `primary`, `outline`, `subtle`, `transparent`

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

Used with it: [`Fluent2Button`](button.md), [`Fluent2FormField`](form-field.md).

## Name a draft

Type a title, then edit or erase it. The draft heading below follows your changes and returns to Untitled when the field is empty.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2FormField(
          labelText: 'Draft title',
          child: Fluent2TextField(
            onChanged: (value) => setState(() => title = value.trim()),
          ),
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
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2FormField(
          labelText: 'Reply',
          child: Fluent2TextField(
            hintText: 'Type T, S or C',
            suggestion: suggestion,
            onChanged: (value) => setState(() => text = value),
          ),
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
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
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
              child: Fluent2FormField(
                labelText: 'Project name',
                child: Fluent2TextField(
                  controller: words,
                  autofocus: true,
                  onSubmitted: (_) => close(save: true),
                ),
              ),
            ),
          )
        : Fluent2Button(
            appearance: Fluent2ButtonAppearance.subtle,
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
