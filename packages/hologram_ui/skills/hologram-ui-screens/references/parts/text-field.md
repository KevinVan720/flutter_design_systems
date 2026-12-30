# Text field: `HologramTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`HologramSelect`](select.md) when the possible answers are known.
- [`HologramSearchField`](search-field.md) for finding something in a list.

## How it is made

`HologramTextField(…)`

- `TextEditingController? controller`: The text's controller; the field keeps its own when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label over the field.
- `String? hintText`: Words shown while it is empty.
- `String? helperText`: Help under it.
- `String? errorText`: The error under it, in the danger light.
- `Widget? leading`: A glyph at its start (a search's lens).
- `Widget? trailing`: A glyph or button at its end.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether its text can be selected but not changed.
- `bool obscureText = false`: Whether its text is hidden (a password).
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalises.
- `List<TextInputFormatter>? inputFormatters`: Formatters run on every change.
- `Iterable<String> autofillHints = const []`: What autofill can put in it.
- `int? maxLines = 1`: The most lines it shows; null to grow.
- `int? minLines`: The least lines it shows.
- `int? maxLength`: The most characters it takes.
- `String? suggestion`: The whole text as it could go on. The part after the caret shows dimmed.
- `ValueChanged<String>? onChanged`: Called on every change.
- `ValueChanged<String>? onSubmitted`: Called on the keyboard's action.
- `VoidCallback? onEditingComplete`: Called when editing completes.
- `String? semanticLabel`: The name for a screen reader, where there is no `labelText`.
- `FormFieldValidator<String>? validator`: Checks its text in a form.
- `FormFieldSetter<String>? onSaved`: Saves its text in a form.
- `AutovalidateMode? autovalidateMode`: When the form checks it.
- `bool required = false`: Whether it has to be filled in.
- `EditableTextContextMenuBuilder? contextMenuBuilder = HologramTextContextMenu.editable`: The menu over a selection: Hologram's (`HologramTextContextMenu`) unless given; null shows none.

Used with it: [`HologramButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The draft heading below follows your changes and returns to Untitled when the field is empty.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramTextField(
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
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramTextField(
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
import 'package:hologram_ui/hologram_ui.dart';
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
              child: HologramTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : HologramButton.text(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
