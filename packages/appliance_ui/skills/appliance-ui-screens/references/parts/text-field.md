# Text field: `ApplianceTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`ApplianceSelect`](select.md) when the possible answers are known.
- [`ApplianceSearchField`](search-field.md) for finding something in a list.

## How it is made

`ApplianceTextField(…)`

- `TextEditingController? controller`: The text's controller; without one the field keeps its own.
- `FocusNode? focusNode`
- `String? labelText`: Visible name of the editable field.
- `String? hintText`: What the well says while it is empty: a format, never the label.
- `String? suggestion`: The whole text as it could go on. The part after the caret shows dimmed.
- `String? helperText`: Help under the well.
- `String? errorText`: What is wrong, under the well beside a red lamp.
- `Widget? label`: The label as a widget, drawn over `labelText`: a `Text` keeps the label's lettering, any other widget is drawn as given.
- `Widget? hint`: The hint as a widget, drawn over `hintText` while the field is empty: a `Text` in the hint's print, any other widget as given.
- `Widget? helper`: The help as a widget, drawn over `helperText`: a `Text` in the help's print, any other widget as given.
- `Widget? error`: The error as a widget, drawn over `errorText` beside the fault lamp; given, the field is in error.
- `String? semanticLabel`: The field's name for a screen reader, when `labelText` is not shown.
- `Widget? leading`: A glyph at the well's start (a search's lens).
- `Widget? trailing`: What stands at the well's end (a unit, a clear key).
- `ValueChanged<String>? onChanged`: Updates the draft heading after each edit.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action key submits the text.
- `VoidCallback? onEditingComplete`: Called when editing completes.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Whether the keyboard starts words or sentences in capitals.
- `bool obscureText = false`: Whether the text is hidden (a password).
- `Iterable<String>? autofillHints`: What the platform may fill in.
- `List<TextInputFormatter>? inputFormatters`: Formatters run on every change.
- `bool enabled = true`: Whether the field takes words.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`
- `int? maxLines = 1`: The most lines; 1 centres one line in the well.
- `int? minLines`: The fewest lines the well shows.

Used with it: [`ApplianceButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The draft heading below follows your changes and returns to Untitled when the field is empty.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceTextField(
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
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceTextField(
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
import 'package:appliance_ui/appliance_ui.dart';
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
              child: ApplianceTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : ApplianceButton.text(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
