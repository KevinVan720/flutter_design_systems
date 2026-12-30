# Rows and forms

## `ExpressiveChoiceGroup`

Large tiles to choose from, one or several.

`ExpressiveChoiceGroup<T>.single(…)`

- `required List<ExpressiveChoiceOption<T>> options`: The options, in order.
- `required T? value`
- `required ValueChanged<T> onChanged`
- `String? semanticLabel`: The name for a screen reader.

`ExpressiveChoiceGroup<T>.multi(…)`: Any of `options`: `onChanged` reports the new set. Also takes `required Set<T> values`. Without `value`.

## `ExpressiveChipRow`

Chips that flow onto more lines.

`ExpressiveChipRow(…)`

- `required List<Widget> children`: The chips, in reading order.
- `bool scrollable = false`: One sideways-scrolling line instead of wrapping.
- `EdgeInsetsGeometry? padding`: Space around the chips inside the scroll (`scrollable` only): the page's side margin, so the first and last chip line up with the page at rest and the chips scroll to the screen's edge.

## `ExpressiveHoldToConfirm`

A button that fills while it is held, for what can't be undone.

`ExpressiveHoldToConfirm(…)`

- `required String label`: The words on the button: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The icon before the words; null: none.
- `bool isDestructiveAction = false`: Whether it deletes something: its words, and what fills it, are in the danger colour.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`ExpressiveChoiceOption<T>(…)`

- `required T value`: What choosing this option reports.
- `required Widget title`: The tile's title.
- `Widget? icon`: The tile's leading glyph.
- `Widget? supportingText`: The tile's second line.
- `bool enabled = true`: Whether it can be chosen.
