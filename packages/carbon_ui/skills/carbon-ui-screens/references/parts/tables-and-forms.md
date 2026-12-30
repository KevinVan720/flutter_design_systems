# Tables and forms

## `CarbonTableController`

Holds a CarbonDataTable's rows, its order, its filter and its pages.

`CarbonTableController<R>(…)`

- `required List<R> rows`
- `required List<CarbonDataColumn<R>> columns`: The columns, in order.
- `Object Function(R)? rowKey`
- `int? pageSize`
- `bool Function(R, String)? filter`: Whether `query` keeps a row; null: every row is kept.

## `CarbonField`

A name, a help text and an error round a control that has none.

`CarbonField(…)`

- `required Widget child`: The control.
- `String? labelText`: What the control is: set over it in the small label type, and its name to a screen reader.
- `Widget? label`: What the control is, drawn over it in place of `labelText` (a `Text` takes the label hand); a screen reader hears `labelText`, else its words.
- `String? helperText`: The help text under it.
- `Widget? helper`: Help under it, in place of `helperText`.
- `String? errorText`: What is wrong, under it; an empty string marks it wrong without words.
- `Widget? error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `bool required = false`: Whether an answer is required: said to a screen reader, and marked.
- `bool enabled = true`: Whether the control takes input: its label fades when not.
- `FocusNode? focusNode`: The control's focus node, so a tap on the label focuses it.
- `bool? mergeSemantics`: Whether the control is one node that takes the label as its name.
- `Widget? counter`: Words at the end of the label row, in the label's type: Carbon's character counter (`.cds--text-area__label-counter`, "12/100").

## `CarbonSwitchListTile`

A setting in one row with its switch.

`CarbonSwitchListTile(…)`

- `required Widget title`: What it turns on.
- `required bool value`: On or off.
- `required ValueChanged<bool>? onChanged`: Called with the next value; null turns it off.
- `Widget? subtitle`: A line under the title.
- `Widget? leading`: A glyph at its start.
- `CarbonStyle? switchStyle`: Overrides for the switch at its end, over `CarbonThemeData.switchStyle`, as `CarbonSwitchIndicator.style` reads them.

## Its pieces

`CarbonDataColumn<R>(…)`

- `required String id`: The key that names it to the controller's sorting (`RawDataTableController.sortBy`, `RawDataTableController.sortColumn`).
- `required String label`: Its heading.
- `Comparable<Object?> Function(R)? sortKey`: What a row sorts by in this column; null: it does not sort.
- `bool numeric = false`: Whether it holds numbers (the design system aligns them to the end).
- `int flex = 1`: Its share of the width.
