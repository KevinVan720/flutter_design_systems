# Text field: `BrutalTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`BrutalSelect`](select.md) when the possible answers are known.
- [`BrutalSearchField`](search-field.md) for finding something in a list.

## How it is made

`BrutalTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`
- `String? labelText`: Visible name of the editable field.
- `String? hintText`: Words in the empty box, in the off grey so they never read as typed: a format or an example, never the label.
- `String? suggestion`: The whole text as it could go on. The part after the caret shows dimmed.
- `String? helperText`: The help text under it.
- `String? errorText`: What is wrong with the text, under the box in red; null when nothing.
- `Widget? label`: The label as a widget, over `labelText` (as `InputDecoration.label` is over its labelText); a `Text` reads as its text.
- `Widget? hint`: The hint as a widget, over `hintText`.
- `Widget? helper`: The help as a widget, over `helperText`.
- `Widget? error`: The error as a widget, over `errorText`; it marks the box as an error.
- `Widget? prefixIcon`: A glyph at the box's start.
- `Widget? suffix`: A widget at the box's end: a unit, a reveal button.
- `bool obscureText = false`: Whether the text is hidden (a password).
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalises.
- `TextDirection? textDirection`: The direction its text and hint run in, as `TextField.textDirection`; null follows the app's.
- `Iterable<String>? autofillHints`: What autofill may offer.
- `List<TextInputFormatter>? inputFormatters`: Formatters run on every edit.
- `ValueChanged<String>? onChanged`: Updates the draft heading after each edit.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action key is pressed; the field then lets go of the focus.
- `bool enabled = true`: Whether it takes input; off, its rule and words go grey.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`
- `int? maxLines = 1`: The most lines it shows; 1 for one line, null for no limit.
- `int? minLines`: The fewest lines it shows.
- `String? semanticLabel`: What a screen reader calls it when `labelText` is not the right name.
- `VoidCallback? onEditingComplete`: Called when the keyboard's action key finishes the edit, in place of the platform's (which lets go of the focus): move to the next field, or add what was typed and stay for the next.
- `Widget Function(Widget)? decorate`: Wraps the editable in your own semantics in place of the field's name and hint (a form library that names, hints and announces its fields): the field then names nothing itself, so give the wrapper the name.
- `Widget Function(Widget)? failureLine`: Wraps the drawn error line in place of its live region (a form library that announces the error itself).
- `FormFieldValidator<String>? validator`: Checks the text in the `RawForm` (or Flutter's `Form`) above, as `TextFormField`'s validator does: the text it returns show under the box in red, its rule turns red, and a failed submit moves the focus here.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form above saves.
- `AutovalidateMode? autovalidateMode`: When `validator` runs before the form is submitted; null: as the form says (after a failed submit, on each edit).

Used with it: [`BrutalButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The draft heading below follows your changes and returns to Untitled when the field is empty.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalTextField(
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
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalTextField(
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
import 'package:brutal_ui/brutal_ui.dart';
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
              child: BrutalTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : BrutalButton.text(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
