# Rows and forms

## `RetroDesktopGroupBox`

A named group of controls inside a window: an etched frame.

`RetroDesktopGroupBox(…)`

- `required Widget title`: The heading displayed above the content.
- `required Widget child`: The widget displayed inside this part.
- `Widget? icon`: The glyph shown with the content.
- `Widget? count`: After the name, in the highlight.

## `RetroDesktopFieldset`

Controls that answer one question together, in a group box.

`RetroDesktopFieldset(…)`

- `required List<Widget> children`: The controls.
- `String? labelText`: The legend: what the controls answer, in the frame's line.
- `String? helperText`: A note under the controls.
- `String? errorText`: What is wrong with the set, in the note's place, or null.
- `bool required = false`: Whether an answer is required: a mark after the legend, "required" spoken.
- `bool enabled = true`: Whether the controls take input.
- `Axis direction = Axis.vertical`: Down (the default) or along, wrapping.

## `RetroDesktopSwitchRow`

A setting with its switch; the whole row turns it.

`RetroDesktopSwitchRow(…)`

- `required Widget label`: The visible or accessible name of this part.
- `required bool value`: Whether the switch is on.
- `String? subtitle`: Supporting text shown with the main content.
- `ValueChanged<bool>? onChanged`
- `FocusNode? focusNode`
- `bool autofocus = false`

## `RetroDesktopCheckRow`

A setting with a checkbox and its text.

`RetroDesktopCheckRow(…)`

- `required Widget label`: The visible or accessible name of this part.
- `String? subtitle`: Supporting text shown with the main content.
- `required bool value`: Whether the box is checked.
- `ValueChanged<bool>? onChanged`
- `bool isError = false`: Whether the row shows the error state, for a value that needs attention.
- `String? errorText`: The text under the label when the setting needs attention, after the warning sign as a field's are; giving them sets `isError`.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `bool mixed = false`: Whether the box shows the mixed mark instead of `value`, heard as mixed: a "Select all" row over a set some of whose boxes are checked.

## `RetroDesktopPopupButton`

Shows what is chosen, and opens the menu it was chosen from.

`RetroDesktopPopupButton(value, …)`

- `Widget value`: The current value to display or edit.
- `Widget? icon`: The glyph shown with the content.
- `VoidCallback? onPressed`
- `FocusNode? focusNode`
- `bool autofocus = false`

## `RetroDesktopDateField`

A day in a form.

`RetroDesktopDateField(…)`

- `required DateTime? value`: The day shown; null: none yet, and `hintText` stands in the box.
- `ValueChanged<DateTime>? onChanged`: Called with the day chosen in the dialog.
- `String? labelText`: The field's name, drawn above its box and spoken as its name.
- `Widget? label`: The label as a widget, drawn in its place; it wins over `labelText`, which stays what a screen reader hears when given.
- `String? hintText`: What the box says while `value` is null.
- `Widget? hint`: The hint as a widget, drawn in its place; it wins over `hintText`.
- `String? helperText`: Supporting text under the box; an error takes their place.
- `Widget? helper`: The helper as a widget, drawn under the box in its place; it wins over `helperText`.
- `String? errorText`: What is wrong, under the box after the warning sign, the box's edge heavier.
- `Widget? error`: The error as a widget, drawn under the box in its place and putting the field in its error state; it wins over `errorText`.
- `String? semanticLabel`: The name a screen reader speaks when there is no `labelText`.
- `DateTime? firstDate`: The first day the dialog offers; null: 1 January 1900.
- `DateTime? lastDate`: The last day the dialog offers; null: 31 December 2100.
- `FormFieldValidator<DateTime>? validator`: Checks `value` in the `RawForm` above; it is given the day shown, or null.
- `FormFieldSetter<DateTime>? onSaved`: Called with the day shown when the `RawForm` above saves.
- `AutovalidateMode? autovalidateMode`: When `validator` runs before the form is submitted; null: as the form says.
- `FocusNode? focusNode`: Optional externally owned focus.
- `bool autofocus = false`: Requests focus when mounted.

## `RetroDesktopList`

Rows in a sunken box, one under the other.

`RetroDesktopList(…)`

- `required List<Widget> children`: The child widgets in reading order.
- `bool share = false`: Whether the rows split the height a stretched window gives the list, so a short list stands open.

## `RetroDesktopListTable`

A list in sorted columns, each row with an icon, a name and a line.

`RetroDesktopListTable(…)`

- `required List<RetroDesktopListTableColumn> columns`: The columns displayed in order.
- `required List<RetroDesktopListTableRow> rows`: The rows displayed in order.
- `int? total`: The total value displayed after the items.
- `int? selected`: The selected row's place, lit across every column.
- `ValueChanged<int>? onSelected`: Selects a row: a press, or the arrows while the list has focus.
- `ValueChanged<int>? onOpen`: Opens a row: a second press soon after the first, Return while the list has focus, or on a phone one press.
- `ValueChanged<int>? onSort`: A press on a column's head, by its place: sort by it.
- `bool ascending = false`: The sorted column runs smallest (or first) first: its triangle points up.
- `String? label`: The list's name for a screen reader.

## `RetroDesktopTaskRow`

A task: a checkbox, its name, when it is due.

`RetroDesktopTaskRow(…)`

- `required Widget title`: The heading displayed above the content.
- `Widget? subtitle`: Secondary information displayed with the main content.
- `String? overdue`: How late the task is, such as '1 day late', shown in the inverted chip; null when it is on time.
- `Widget? time`: The time label displayed with the item.
- `String? flexibleTime`: The flexible-time label shown when no exact time is required.
- `bool bell = false`: Whether a reminder bell accompanies the due time.
- `int? priority`: The priority represented by the item.
- `bool value = false`: Whether the task is complete; completed titles are struck through.
- `bool selected = false`: Whether this row uses the selection highlight.
- `bool isFirst = false`: Omits the top separator when this row starts a list.
- `ValueChanged<bool>? onChanged`: Reports a request to change the completion state.
- `VoidCallback? onPressed`
- `FocusNode? focusNode`
- `bool autofocus = false`

## `RetroDesktopSections`

What one window holds, one part under the other at the window's distance.

`RetroDesktopSections(…)`

- `required List<Widget> children`: The child widgets in reading order.
- `double gap = 12`: Space between adjacent items in logical pixels.

## `RetroDesktopHoldToConfirm`

A button that is held down, for what can't be undone.

`RetroDesktopHoldToConfirm(…)`

- `required String label`: The words on the button: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The icon before the words; null: none.
- `bool isDestructiveAction = false`: Whether it deletes something: the stop sign stands before the words.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`RetroDesktopListTableColumn(label, …)`

- `String label`: The visible or accessible name of this part.
- `double? width`: The width in logical pixels.
- `bool sorted = false`: Whether this column identifies the active sort order.
- `bool figures = true`: Whether its cells are figures, in the fixed-width surface.
- `bool end = false`: Whether its cells and head stand at its end.

`RetroDesktopListTableRow(…)`

- `required String title`: The heading displayed above the content.
- `String? subtitle`: Supporting text shown with the main content.
- `Widget icon = const Icon(RetroDesktopGlyphs.fileText)`: The glyph shown with the content.
- `bool selected = false`: The icon takes the highlight: pinned, starred, playing.
- `List<(String, String?)> cells = const []`: `(figure, small line)`.
- `VoidCallback? onPressed`
