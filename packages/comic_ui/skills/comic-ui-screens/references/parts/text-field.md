# Text field: `ComicTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`ComicTextArea`](text-area.md) for an answer of several lines.
- [`ComicSelect`](select.md) when the possible answers are known.
- [`ComicSearchField`](search-field.md) for finding something in a list.

## How it is made

`ComicTextField(…)`

- `TextEditingController? controller`: The caller-owned editing controller.
- `String? initialValue`: Initial text when no editing controller is supplied.
- `String? hintText`: Placeholder text shown when the field is empty.
- `String? suggestion`: The whole text as it could go on. The part after the caret shows dimmed.
- `ValueChanged<String>? onChanged`: Updates the draft heading after each edit.
- `ValueChanged<String>? onSubmitted`: Reports text submitted from the keyboard.
- `Widget? trailing`: Content after the main words.
- `Widget? leading`: Content before the main words.
- `int maxLines = 1`: The most lines the field shows before it scrolls; above one it is a note box.
- `int? minLines`: The fewest lines the field shows; null shows `maxLines` from the start.
- `String? prefixText`: Text displayed before the editable value.
- `TextInputType? keyboardType`: The keyboard requested for editing.
- `TextDirection? textDirection`: The direction of the entered text, as `TextField.textDirection`; null follows the ambient `Directionality`.
- `bool onPaper = false`: Uses the paper surface for a reply, in light mode.
- `bool obscureText = false`: Hides entered text.
- `String? labelText`: Visible name of the editable field.
- `String? helperText`: Supporting text under the field; an error takes its place.
- `String? errorText`: The error message and invalid semantics, when present.
- `bool enabled = true`: Whether input and selection are available.
- `FocusNode? focusNode`: An optional focus node owned by the caller.
- `bool autofocus = false`: Whether the field requests initial focus.
- `TextInputAction? textInputAction`: The action shown on the keyboard.
- `Iterable<String>? autofillHints`: Hints passed to the platform autofill service.
- `List<TextInputFormatter>? inputFormatters`: Input formatters applied by Flutter's text editor.
- `bool password = false`: A password editor with a reveal control, initially hidden.
- `(String, String)? revealLabels`: Spoken reveal and conceal labels, in that order.
- `VoidCallback? onEditingComplete`: Replaces the editor's default focus traversal after submission.
- `Widget Function(Widget)? decorate`: Decorates the editable input with application semantics.
- `Widget Function(Widget)? failureLine`: Decorates the visible error line, for example as a live region.
- `bool nameOnly = false`: Keeps the placeholder out of the editor's accessible name.
- `bool showLabel = true`: False to retain the spoken label without drawing a separate line.
- `bool required = false`: Whether it must be filled: a mark beside the label, and said aloud, as a `ComicDateField`'s and a `ComicFormField`'s are.
- `FormFieldValidator<String>? validator`: Checks the text in the `RawForm` (or Flutter's `Form`) above, as `TextFormField`'s validator does: the text it returns show under the field, its border turns to the danger tone, and a failed submit moves focus here.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form above saves.
- `AutovalidateMode? autovalidateMode`: When `validator` runs before the form is submitted; null: as the form says (after a failed submit, on each edit).

Used with it: [`ComicButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The draft heading below follows your changes and returns to Untitled when the field is empty.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicTextField(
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
import 'package:comic_ui/comic_ui.dart';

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
        ComicTextField(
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
import 'package:comic_ui/comic_ui.dart';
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
              child: ComicTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : ComicButton.text(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
