# Combobox: `TermCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`TermSelect`](select.md) for a list short enough to look through.
- [`TermTagInput`](multi-select.md) for several answers.
- [`TermTextField`](search-field.md) for narrowing a list on the page.

## How it is made

`TermCombobox<T>(…)`

- `required List<T> options`: The three city suggestions.
- `String Function(T)? displayStringForOption`: The text for an option; null: its `toString`.
- `ValueChanged<T>? onSelected`: Commits the chosen city to the destination.
- `T? value`: The option taken, if any.
- `bool Function(T)? isOptionEnabled`: Whether an option can be taken; null: every one.
- `String? labelText`: Names the field.
- `String? hintText`: The dim text while it is empty.
- `String? helperText`: Help under the text.
- `Widget? label`: The label as a widget, in place of `labelText`'s text (see `TermTextField.label`).
- `Widget? hint`: The hint as a widget, in place of `hintText`.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `Widget? prompt`: A glyph before the text: `Text('>')`, an icon.
- `String? emptyText`: What the list says when nothing matches.
- `RawOptionSearch<T>? search`: Looks the options up for the text typed, in place of filtering `options`; it may be async.
- `Duration? debounceDuration`: How long the typing rests before `search` runs; null: at every change.
- `String? loadingText`: What the list says while `search` runs.
- `String? searchFailedText`: What the list says when `search` fails.
- `String? retryText`: The row under `searchFailedText` that runs `search` again.
- `TextEditingController? controller`: The text typed; one given is the caller's to dispose.
- `FocusNode? focusNode`
- `String? errorText`: What is wrong, in the frame's bottom line after a `✗`, the frame in the danger colour, as `TermTextField.errorText`.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class FindCity extends StatefulWidget {
  const FindCity({super.key});

  @override
  State<FindCity> createState() => _FindCityState();
}

class _FindCityState extends State<FindCity> {
  String? city;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          value: city,
          onSelected: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```
