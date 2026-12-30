# Text field: `RetroDesktopTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`RetroDesktopTextArea`](text-area.md) for an answer of several lines.
- [`RetroDesktopSelect`](select.md) when the possible answers are known.
- [`RetroDesktopSearchField`](search-field.md) for finding something in a list.

## How it is made

`RetroDesktopTextField(…)`

- `TextEditingController? controller`: An optional externally owned controller; the caller disposes it.
- `String? initialValue`: The first text when no controller supplies them (Flutter's `TextFormField.initialValue`).
- `String? hintText`: Placeholder text shown while the input has no value.
- `Widget? hint`: The hint as a widget, drawn in its place; it wins over `hintText`.
- `ValueChanged<String>? onChanged`: Updates the draft heading after each edit.
- `ValueChanged<String>? onSubmitted`: Called when the user submits the entered text.
- `Widget? leading`: A widget at the box's start, usually an `Icon`, which takes the field's icon size and colour.
- `Widget? trailing`: Optional content after the main content in reading order.
- `int lines = 1`: The number of visible text or placeholder lines.
- `int? maxLines`: The most lines the box grows to: it is as high as its words from `lines` up to here, and scrolls from there on.
- `String? suggestion`: The whole text as it could go on. The part after the caret shows dimmed.
- `TextInputType? keyboardType`: The platform keyboard requested for this input.
- `String? labelText`: Visible name of the editable field.
- `Widget? label`: The label as a widget, drawn in its place; it wins over `labelText`, which stays what a screen reader hears when given.
- `String? helperText`: The text under the editor.
- `Widget? helper`: The helper as a widget, drawn under the box in its place; it wins over `helperText`.
- `String? errorText`: An error to show under the editor, with the box's heavier edge; while it is given it wins over the `validator`'s.
- `Widget? error`: The error as a widget, drawn under the box in its place and putting the field in its error state; it wins over `errorText`.
- `bool enabled = true`: Whether the editor accepts input.
- `FocusNode? focusNode`: Optional externally owned editor focus.
- `bool autofocus = false`: Requests focus when mounted.
- `TextInputAction? textInputAction`: The platform keyboard's action.
- `Iterable<String>? autofillHints`: Autofill hints for the platform.
- `List<TextInputFormatter>? inputFormatters`: Transformations applied to user edits.
- `bool obscureText = false`: Hides the typed text, as a password's dots.
- `VoidCallback? onEditingComplete`: Completes platform editing before the submit callback.
- `FormFieldValidator<String>? validator`: Checks the text in the `RawForm` above: a message says what is wrong, null that it is right.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `RawForm` above saves.
- `AutovalidateMode? autovalidateMode`: When `validator` runs before the form is submitted; null: as the form says.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Name a draft

Type a title, then edit or erase it. The draft heading below follows your changes and returns to Untitled when the field is empty.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopTextField(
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
    ),
  );
}
```

## Take a suggestion

Type T, S or C. The rest of a sentence shows dimmed after the caret: Tab takes all of it, Alt or Ctrl with the arrow key takes a word, and Escape hides it. By touch, press the small button beside the words.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopTextField(
            labelText: 'Reply',
            hintText: 'Type T, S or C',
            suggestion: suggestion,
            onChanged: (value) => setState(() => text = value),
          ),
          const SizedBox(height: 12),
          Text(text.isEmpty ? 'No reply yet' : text),
        ],
      ),
    ),
  );
}
```

## Edit in place

Choose the project name and it turns into a field. Enter or leaving the field saves, and Escape puts the old name back. The field and the button are ordinary ones; the example shows how to swap them.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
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
    child: RetroDesktopSurface(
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
                child: RetroDesktopTextField(
                  labelText: 'Project name',
                  controller: words,
                  autofocus: true,
                  onSubmitted: (_) => close(save: true),
                ),
              ),
            )
          : RetroDesktopButton.text(
              Text(name, semanticsLabel: 'Rename $name'),
              autofocus: edited,
              onPressed: edit,
            ),
    ),
  );
}
```
