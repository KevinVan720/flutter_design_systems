# Text field: `NeumorphicTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`NeumorphicTextArea`](text-area.md) for an answer of several lines.
- [`NeumorphicSelect`](select.md) when the possible answers are known.
- [`NeumorphicSearchField`](search-field.md) for finding something in a list.

## How it is made

`NeumorphicTextField(…)`

- `TextEditingController? controller`: An optional externally owned text controller.
- `String? initialValue`: The initial text when no controller is supplied.
- `Widget? label`: The label drawn over the field, in place of `labelText`'s text; a screen reader reads `labelText`, or the label's text when it is a `Text`.
- `String? labelText`: Visible name of the editable field.
- `Widget? hint`: What the empty field shows, in place of `hintText`, in the hint's lettering.
- `String? hintText`: Placeholder text shown when the input is empty.
- `Widget? helper`: The help drawn under the field, in place of `helperText`'s text; a screen reader reads `helperText`, or the help's text when it is a `Text`.
- `String? helperText`: Supporting text beneath the input.
- `Widget? error`: The failure drawn under the field, in place of `errorText`'s text; the field is in error while either is given, and a screen reader reads `errorText`, or the error's text when it is a `Text`.
- `String? errorText`: An error message displayed beneath the input.
- `ValueChanged<String>? onChanged`: Updates the draft heading after each edit.
- `ValueChanged<String>? onSubmitted`: Called when the user submits the current text.
- `VoidCallback? onEditingComplete`: Called when the user finishes editing.
- `Widget? leading`: Optional content before the main text.
- `Widget? trailing`: Optional content after the editable text.
- `int maxLines = 1`: The number of visible input lines; values above one use the multiline role.
- `int? minLines`: The lines an empty field shows; a field of more `maxLines` grows to them as it is written, as a chat's does.
- `String? suggestion`: The whole text as it could go on. The part after the caret shows dimmed.
- `Widget? counter`: The count or limit drawn under the field's end, in place of `counterText`.
- `String? counterText`: Words describing the input count or limit.
- `double? minHeight`: The requested minimum height, before the platform target minimum.
- `TextInputType? keyboardType`: The keyboard layout requested from the platform.
- `TextInputAction? textInputAction`: The action shown on the platform keyboard.
- `Iterable<String>? autofillHints`: Autofill purposes supplied to the platform text input.
- `List<TextInputFormatter>? inputFormatters`: Formatters applied to user edits in order.
- `FocusNode? focusNode`: An optional externally owned focus node.
- `bool autofocus = false`: Whether to request focus when first attached.
- `bool enabled = true`: Whether the control accepts user interaction.
- `bool readOnly = false`: Whether text can be selected but not edited.
- `bool obscureText = false`: Whether to obscure the entered text.
- `int? maxLength`: The maximum number of input characters, when specified.
- `(String, String)? revealLabels`: Caller-provided text for the password's show and hide actions.

Used with it: [`NeumorphicButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The draft heading below follows your changes and returns to Untitled when the field is empty.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicTextField(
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
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicTextField(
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
import 'package:neumorphism_ui/neumorphism_ui.dart';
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
              child: NeumorphicTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : NeumorphicButton.text(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
