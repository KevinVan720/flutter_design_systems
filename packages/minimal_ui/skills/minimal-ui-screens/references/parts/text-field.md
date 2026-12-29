# Text field: `MinimalTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`MinimalTextArea`](text-area.md) for an answer of several lines.
- [`MinimalSelect`](select.md) when the possible answers are known.
- [`MinimalSearchField`](search-field.md) for finding something in a list.

## How it is made

`MinimalTextField(…)`

- `String? labelText`: Visible name of the editable field.
- `Widget? label`: The label as a widget, drawn in `labelText`'s place in the label's type; a screen reader hears `labelText`, else the widget's words.
- `String? hintText`: What an empty field says.
- `Widget? hint`: The hint as a widget, shown while the field is empty in the hint's type; a screen reader hears `hintText`, else the widget's words.
- `String? errorText`: The message under the field; also turns its rule to the destructive colour.
- `Widget? error`: The error as a widget, drawn in `errorText`'s place and announced as it appears (`errorText`, else the widget's words); it turns the rule to the destructive colour as `errorText` does.
- `Widget? icon`: A glyph at the field's start, in the tertiary colour.
- `TextEditingController? controller`: The text; null keeps its own.
- `bool obscureText = false`: Whether it hides what is typed.
- `int maxLines = 1`: Above 1 the field becomes a notes box that grows to this many lines and scrolls past them.
- `int? minLines`: Where the field rests; unstated it is `maxLines`, so a notes box stands at its full height.
- `ValueChanged<String>? onChanged`: Updates the draft heading after each edit.
- `bool bare = false`: The page-as-field register: no box, no rule, no label.
- `TextStyle? textStyle`: The bare register's type step; `MinimalThemeData.bodyLarge` unstated.
- `FocusNode? focusNode`: Its focus; null keeps its own.
- `bool enabled = true`: Whether it takes input.
- `bool readOnly = false`
- `bool autofocus = false`: Whether it takes focus when it first shows.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`
- `ValueChanged<String>? onSubmitted`: Reports the text when the keyboard's action is pressed.
- `Iterable<String>? autofillHints`: What the platform may fill it with: an email, a password.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the keyboard capitalises.
- `bool autocorrect = true`: Whether the keyboard corrects spelling.
- `bool? enableSuggestions`: Whether the keyboard offers and learns suggestions; unstated, off for an `obscureText` field and on otherwise.
- `String? helperText`: A quiet line under the field; the `errorText` replaces it.
- `Widget? helper`: The help as a widget, drawn in `helperText`'s place; a screen reader hears `helperText`, else the widget's words.
- `bool clearable = false`: Show a clear glyph at the end while the field holds text.
- `ValueChanged<bool>? onFocusChange`: Reports when it gains or loses focus.
- `bool mono = false`: Set the value (and hint) in Geist Mono with tabular figures.
- `Widget? suffix`: A unit at the field's end (`Text('pages')`, `Text('min')`): words, so in the body typeface, quiet, beside a mono value.
- `List<TextInputFormatter>? inputFormatters`: What the field lets through as it is typed: digits only for a code, a length cap.
- `VoidCallback? onEditingComplete`: Runs when the keyboard's action finishes editing, before `onSubmitted`; unstated, the field's own default (Next moves focus on, Done unfocuses).
- `Widget? trailing`: A control at the box's end, after the value (and the clear glyph): a show/hide toggle, typically a small ghost `MinimalIconButton`.
- `bool invalid = false`: Paint the error register — the danger rule and ring — without a message of the field's own, for a caller that prints the failure itself.
- `bool required = false`: Whether it must be filled: a quiet asterisk after `labelText`, and "required" said with its name, as `MinimalFormField.required`.
- `Widget Function(Widget)? fieldBuilder`: Wraps the text input inside the field's one screen-reader node: for a caller that names and describes the field itself (a `Semantics` with its label and hint, an announcer), so what it says lands on the field's own node rather than on a node around the whole box.
- `String? suggestion`: The whole text as it could go on. The part after the caret shows dimmed.

## Its pieces

`MinimalButtonVariant`: `primary`, `secondary`, `ghost`, `destructive`

Used with it: [`MinimalButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The draft heading below follows your changes and returns to Untitled when the field is empty.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalTextField(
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
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalTextField(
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
import 'package:minimal_ui/minimal_ui.dart';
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
              child: MinimalTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : MinimalButton(
            variant: MinimalButtonVariant.ghost,
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
