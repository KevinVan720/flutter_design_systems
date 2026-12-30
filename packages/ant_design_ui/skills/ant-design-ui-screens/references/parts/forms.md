# Forms

## `AntForm`

The fields of a form, evenly spaced and of one size.

`AntForm(…)`

- `required List<Widget> children`: The fields, and what stands between them.
- `AntSize size = AntSize.middle`: How large they are.
- `AntFieldVariant variant = AntFieldVariant.outlined`: How their boxes look.
- `AntLabelPosition labelPosition = AntLabelPosition.top`: Where their names stand.
- `double labelWidth = 120`: How wide the names are where they stand beside their fields.

## `AntField`

A name and a line of help round a control that has none of its own.

`AntField(…)`

- `String? labelText`: Its name.
- `String? helperText`: The help text under it.
- `String? errorText`: What is wrong, in place of `helperText`; an empty string marks the control without words.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The control's focus: a tap on the name gives it.
- `bool? mergeSemantics`: Whether the name, the control and the help are read as one; decided by the control when null.
- `required Widget child`: The control.

## `AntUploadList`

The files that were taken, on their way or there.

`AntUploadList(…)`

- `required List<AntUploadFile> files`: The files.

## `AntUploadPictures`

The pictures that were taken, in small squares.

`AntUploadPictures(…)`

- `required List<AntUploadFile> files`: The pictures.
- `VoidCallback? onAdd`: Opens the files for one more; there is no plus when null.
- `String? addLabel`: What the plus says: under it on a computer, to a screen reader on a phone.
- `int? maxCount`: How many there can be: the plus goes with the last.

## `AntHoldToConfirm`

A button that has to be held, for a step that should never happen by accident.

`AntHoldToConfirm(…)`

- `required String label`: The words on the button: what holding does.
- `required RawConfirmCallback? onConfirm`: Called at the end of `duration`; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: An icon before the words.
- `bool isDestructiveAction = false`: Whether it destroys something: red words, and red behind them.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `AntColorPanel`

All colours, open on the page.

`AntColorPanel(…)`

- `required Color value`: The colour.
- `required ValueChanged<Color> onChanged`: Called with the colour as it changes.
- `bool showAlpha = true`: Whether it can be made clear.
- `Map<String, Color>? presets`: Colours to choose from, by the names a screen reader says.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntLabelPosition`: `top`, `side`

`AntSize`: `small`, `middle`, `large`

`AntUploadFile(…)`

- `required String name`: Its name.
- `AntUploadStatus status = AntUploadStatus.done`: How far it has come.
- `double? progress`: How much of it is there, from 0 to 1, while it is on its way.
- `Widget? picture`: The picture itself, small.
- `VoidCallback? onPressed`: Opens it.
- `VoidCallback? onRemove`: Takes it away: a button at its end when given.
