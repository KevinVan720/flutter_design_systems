# Boxes and rows

## `BrutalDisclosureGroup`

Headings that open, in one ruled box.

`BrutalDisclosureGroup(…)`

- `required List<BrutalDisclosure> children`: The disclosures, from the top.

## `BrutalHoldToConfirm`

A button that has to be held, for a step that takes something away.

`BrutalHoldToConfirm(…)`

- `required String label`: What holding does.
- `required RawConfirmCallback? onConfirm`: Called when the button is full; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it has to be held.
- `String? workingLabel`: The label while the Future runs; null uses "Working".
- `String? doneLabel`: The label when it is done; null uses "Done".
- `Widget? icon`: The icon before the label; null for none.
- `bool isDestructiveAction = false`: Whether this destroys something; the button is then red.
- `RawConfirmErrorCallback? onError`: Called with an error of `onConfirm`; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`BrutalDisclosure`](disclosure.md).
