# Text field: `LedgerTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`LedgerTextArea`](text-area.md) for an answer of several lines.
- [`LedgerSelect`](select.md) when the possible answers are known.
- [`LedgerSearchField`](search-field.md) for finding something in a list.

## How it is made

`LedgerTextField(…)`

- `TextEditingController? controller`: The text; the field's own when null.
- `FocusNode? focusNode`: Its focus; the field's own when null.
- `String? labelText`: Visible name of the editable field.
- `String? hintText`: Shown while it is empty, in the tertiary text colour.
- `String? suggestion`: The whole text as it could go on. The part after the caret shows dimmed.
- `String? helperText`: Help under the rule.
- `String? errorText`: What is wrong, under the rule in the danger red; null while it is fine.
- `String? prefix`: Before the text, in the serif: a currency sign, a unit.
- `Widget? trailing`: After the text: a small button (a clear, a reveal).
- `bool isRequired = false`: Whether it must be filled: its label carries a mark, and a screen reader says so.
- `bool enabled = true`: Whether it takes input.
- `bool readOnly = false`: Whether its text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden (a password).
- `bool autofocus = false`
- `TextInputType? keyboardType`: The keyboard the field asks for.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalizes the text.
- `List<TextInputFormatter>? inputFormatters`: Formatters run over the text as they are typed.
- `Iterable<String>? autofillHints`: What the platform's autofill may fill in.
- `int? maxLines = 1`: How many lines it grows to; 1 keeps it to one, null lets it grow.
- `int? minLines`: How many lines it stands at the least.
- `ValueChanged<String>? onChanged`: Updates the draft heading after each edit.
- `ValueChanged<String>? onSubmitted`: Called with the text when the keyboard submits them; the field gives up the focus.
- `VoidCallback? onEditingComplete`: Called when the keyboard's action key is pressed, in place of the field giving up the focus; see `onSubmitted`.
- `FormFieldValidator<String>? validator`: Checks the text when the enclosing `RawForm` (or Flutter's `Form`) validates, as `TextFormField`'s validator does: the text it returns show under the field as its `errorText` would.
- `FormFieldSetter<String>? onSaved`: Given the text when the enclosing form saves.
- `AutovalidateMode? autovalidateMode`: When `validator` runs before the form is submitted; null: as the form says.

Used with it: [`LedgerButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The draft heading below follows your changes and returns to Untitled when the field is empty.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerTextField(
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
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerTextField(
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
import 'package:ledger_ui/ledger_ui.dart';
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
              child: LedgerTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : LedgerButton.text(
            Text(name, semanticsLabel: 'Rename $name'),
            autofocus: edited,
            onPressed: edit,
          ),
  );
}
```
