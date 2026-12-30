# Forms

## `KeycapSwitchListTile`

A setting in one row with its switch.

`KeycapSwitchListTile(…)`

- `required Widget title`: The title, usually a `Text`.
- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `Widget? subtitle`: A second line below the title.
- `Widget? leading`: An icon at the start.
- `int maxSubtitleLines = 1`: The largest number of lines of the `subtitle`.

## `KeycapHoldToConfirm`

A key that has to be held, for a step that should never happen by accident.

`KeycapHoldToConfirm(…)`

- `required String label`: The text on the button, which says what it does.
- `required RawConfirmCallback? onConfirm`: Called when it has been held long enough; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it has to be held.
- `String? workingLabel`: The text while the Future of `onConfirm` runs; null says "Working" in the user's language.
- `String? doneLabel`: The text when it is done; null says "Done" in the user's language.
- `Widget? icon`: An icon before the text; null shows none.
- `bool isDestructiveAction = false`: Whether it destroys something.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
