# Rows and forms

## `StreamlineField`

Any control with its label over it and its help or error under it.

`StreamlineField(…)`

- `required String label`: The words above the control, engraved in capitals where the language has them.
- `required Widget child`: The control.
- `String? helperText`: A message below, when there is no `errorText`.
- `String? errorText`: An error below, in the error ink with its mark.
- `bool enabled = true`: Whether the control takes input: the label and message dim with it.
- `bool group = false`: Whether `child` is a group of controls with names of their own.

## `StreamlineDateField`

A day typed in a form.

`StreamlineDateField(…)`

- `required DateTime? value`: The date.
- `required ValueChanged<DateTime?>? onChanged`: Called with each new date, or null when it is cleared; null turns it off.
- `DateTime? firstDate`: The first day that can be chosen.
- `DateTime? lastDate`: The last day that can be chosen.
- `String? label`: The words above the window.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

## `StreamlineTimeField`

A time typed in its parts.

`StreamlineTimeField(…)`

- `required StreamlineTimeOfDay? value`: The time.
- `required ValueChanged<StreamlineTimeOfDay?>? onChanged`: Called with each new time, or null when it is cleared; null turns it off.
- `String? label`: The words above the window.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool showSeconds = false`: Whether it takes seconds.
- `bool? alwaysUse24HourFormat`: Whether it keeps a 24-hour clock; the system's choice when null.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

## `StreamlineTagInput`

A field that gathers words as tags.

`StreamlineTagInput<T>(…)`

- `required List<T> values`: The tags.
- `required ValueChanged<List<T>> onChanged`: Called with the new tags.
- `Iterable<T> options = const []`: What it suggests.
- `String Function(T) displayStringForOption = _words`: A tag's words.
- `T? Function(String)? onCreate`: Turns typed words into a tag; only `options` may be tags when null.
- `int? maxTags`: The most tags it takes.
- `List<String> separators = const [',']`: What ends a tag besides Enter.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? label`: A label above it.
- `String? hintText`: A hint while it has no tags.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool enabled = true`: Whether it can be used.

## `StreamlineHoldToConfirm`

A key held down until it is lit through, for what can't be undone.

`StreamlineHoldToConfirm(…)`

- `required String label`: The words on the key: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is lit through; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The icon before the words; null: none.
- `bool isDestructiveAction = false`: Whether it deletes something: a dark key with a red legend, which lights in signal red.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
