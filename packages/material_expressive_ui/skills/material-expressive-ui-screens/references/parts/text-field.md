# Text field: `ExpressiveTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`ExpressiveTextArea`](text-area.md) for an answer of several lines.
- [`ExpressiveSelect`](select.md) when the possible answers are known.
- [`ExpressiveSearchField`](search-field.md) for finding something in a list.

## How it is made

`ExpressiveTextField(…)`

- `TextEditingController? controller`: The text; the field keeps its own when null.
- `FocusNode? focusNode`: The focus node; the field makes its own when null.
- `ExpressiveTextFieldKind kind = ExpressiveTextFieldKind.filled`: Filled or outlined.
- `bool rounded = false`: Expressive's rounded container (`TextFieldDefaults.roundedShape`) instead of the style's own.
- `bool tonal = false`: Expressive's tonal colours (`tonalColors()`): a filled field on `surfaceContainer` with no indicator, an outlined one on `onPrimary` with an `outlineVariant` outline.
- `String? labelText`: The label: inside the field when it is empty and unfocused, minimized otherwise.
- `Widget? label`: The label as a widget, drawn in the label's type and colour as it springs between its places; over `labelText` when both are given.
- `ExpressiveLabelPosition? labelPosition`: Where the label rests once minimized; null is the style's own — inside a filled or tonal field, in an outlined field's cutout.
- `bool alwaysMinimizeLabel = false`: Whether the label stays minimized even when the field is empty and unfocused (Compose's label position with `alwaysMinimize = true`).
- `String? hintText`: Shown while the field is empty and its label minimized.
- `Widget? hint`: A widget shown in place of `hintText`, as `InputDecoration.hint`: drawn in the hint's style, while the field is empty and its label minimized.
- `String? suggestion`: The whole text as it could go on. The part after the caret shows dimmed.
- `Widget? leading`: The leading icon (an `Icon` or `ExpressiveIcon`), in the field's icon colour at 24dp, centred in Compose's 48dp icon box.
- `Widget? trailing`: The trailing icon or icon button, like `leading`.
- `Widget? prefix`: Before the input (`Text('$')`, `Text('+1')`), shown with the input, in the input's type and the prefix colour.
- `Widget? suffix`: After the input (`Text('kg')`, `Text('.com')`), shown with the input, in the input's type and the suffix colour.
- `String? helperText`: The line under the field: help, a format, a hint of what goes here.
- `Widget? helper`: The helper line as a widget, in the supporting type and colour; over `helperText` when both are given.
- `String? errorText`: What is wrong with the input, as `InputDecoration.errorText`: shown instead of `helperText` in the error colours, and puts the field in error.
- `Widget? error`: The error as a widget, in the supporting type and the error colour, putting the field in its error state; `errorText` wins when both are given.
- `int? maxLength`: The most characters the field takes; shows the counter.
- `bool obscureText = false`: Obscures the input (`SecureTextField`): no suggestions, no autocorrect, the input shown as dots.
- `bool revealable = true`: Whether a `obscureText` field has a visibility toggle.
- `bool enabled = true`: Whether the field takes input; a disabled field is dimmed and skipped by focus.
- `bool readOnly = false`: Whether the text can be selected and copied but not edited.
- `bool autofocus = false`: Whether the field takes focus when first built.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalizes.
- `Iterable<String>? autofillHints`: What autofill may fill the field with.
- `List<TextInputFormatter>? inputFormatters`: Formatters every edit runs through.
- `ValueChanged<String>? onChanged`: Updates the draft heading after each edit.
- `ValueChanged<String>? onSubmitted`: Told the text when the keyboard's action key is pressed.
- `VoidCallback? onEditingComplete`: Told when editing completes (the action key), before `onSubmitted`.
- `GestureTapCallback? onTap`: Told on a tap on the field (a read-only field that opens a picker).
- `String? semanticLabel`: Visible name of the editable field.
- `Widget Function(Widget)? decorate`: Wraps the editable alone, inside the field's own node, so what it adds to the semantics (a name, a hint) is the input's, and the field's trailing controls (a reveal toggle, a clear button) stay controls of their own.
- `TextStyle? textStyle`: The typed text's style over the field's `bodyLarge` (its colour over the field's text colour).
- `FormFieldValidator<String>? validator`: Checks the text when an enclosing `Form` validates (or as `autovalidateMode` says): the message it returns shows as the error, after `errorText` and `error`.
- `FormFieldSetter<String>? onSaved`: Told the text when an enclosing `Form` saves.
- `AutovalidateMode? autovalidateMode`: When `validator` runs on its own; on the `Form`'s word only when null.

## Its pieces

`ExpressiveLabelPosition`: `inside`, `cutout`

`ExpressiveTextFieldKind`: `filled`, `outlined`

Used with it: [`ExpressiveTextButton`](buttons.md).

## Name a draft

Type a title, then edit or erase it. The draft heading below follows your changes and returns to Untitled when the field is empty.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveTextField(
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
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveTextField(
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
import 'package:material_expressive_ui/material_expressive_ui.dart';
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
              child: ExpressiveTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : ExpressiveTextButton(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
