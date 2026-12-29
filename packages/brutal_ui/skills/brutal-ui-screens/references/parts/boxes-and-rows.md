# Boxes and rows

## `BrutalDisclosureGroup`

Headings that open, in one ruled box.

`BrutalDisclosureGroup(…)`

- `required List<BrutalDisclosure> children`: The disclosures, top to bottom.

## `BrutalHoldToConfirm`

A button that has to be held, for a step that takes something away.

`BrutalHoldToConfirm(…)`

- `required String label`: The words on the button: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The icon before the words; null: none.
- `bool isDestructiveAction = false`: Whether it takes something away: its words, and what fills it, are red.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`
- `bool autofocus = false`

Used with it: [`BrutalDisclosure`](disclosure.md).
