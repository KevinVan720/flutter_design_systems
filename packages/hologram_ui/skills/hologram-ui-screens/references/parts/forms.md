# Forms

## `HologramHoldToConfirm`

A button that has to be held, for a step that should never happen by accident.

`HologramHoldToConfirm(…)`

- `required String label`: The label.
- `required RawConfirmCallback? onConfirm`: Called when it is full; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it has to be held.
- `String? workingLabel`: The text while the Future of `onConfirm` runs; null uses "Working" in the user's language.
- `String? doneLabel`: The text when it is done; null uses "Done" in the user's language.
- `Widget? icon`: The icon before the label; null shows none.
- `bool isDestructiveAction = false`: Whether it destroys something.
- `RawConfirmErrorCallback? onError`: Called with an error of `onConfirm`; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
