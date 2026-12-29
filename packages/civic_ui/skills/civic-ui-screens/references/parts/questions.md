# Questions

## `CivicErrorSummary`

What has to be put right, over the page's heading.

`CivicErrorSummary(…)`

- `required Widget title`: The title: There is a problem, in the reader's language; most often a `Text`.
- `required List<CivicErrorSummaryItem> errors`: The problems, in the order the fields stand.
- `bool autofocus = true`: Whether it takes the focus as it appears, and again on each send that fails.
- `Object? submission`: The send this summary answers, such as a count of sends: a new value takes the focus back to the summary and brings it into view, even when the problems are the same.
- `FocusNode? focusNode`

## `CivicFieldset`

Several controls under one question.

`CivicFieldset(…)`

- `required List<Widget> children`: The controls.
- `String? labelText`: The question: the group's name.
- `String? helperText`: How to answer.
- `String? errorText`: What to fix; null while the answers are fine.
- `Widget? label`: The label as a widget, in place of `labelText`: a `Text` is set as the label's words are, and a screen reader hears its text.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `Widget? error`: The error as a widget, in place of `errorText`: it puts the field in error.
- `bool isPageHeading = false`: Whether the legend is the page's heading.
- `Axis direction = Axis.vertical`: Whether the controls stand down the page or along it: a date's boxes stand along it, wrapping when the line is full.

## `CivicDateInput`

A date in three boxes.

`CivicDateInput(…)`

- `required String dayLabel`: The day box's label, in the reader's language.
- `required String monthLabel`: The month box's label.
- `required String yearLabel`: The year box's label.
- `String? labelText`: The question.
- `String? helperText`: An example of the answer.
- `String? errorText`: What is wrong with the date; null while it is fine.
- `Widget? label`: The label as a widget, in place of `labelText`: a `Text` is set as the label's words are, and a screen reader hears its text.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `Widget? error`: The error as a widget, in place of `errorText`: it puts the field in error.
- `Set<CivicDatePart> errorParts = const {}`: The boxes to put right.
- `bool isPageHeading = false`: Whether the question is the page's heading.
- `TextEditingController? dayController`: The day's words; the box's own when null.
- `TextEditingController? monthController`: The month's words.
- `TextEditingController? yearController`: The year's words.
- `FocusNode? dayFocusNode`: The day box's focus; an error summary's link focuses it.
- `FocusNode? monthFocusNode`: The month box's focus.
- `FocusNode? yearFocusNode`: The year box's focus.
- `void Function(CivicDatePart, String)? onChanged`: Called with the box and its text as they are typed.
- `bool enabled = true`: Whether the boxes take input.

## `CivicConfirmationPanel`

Says that it is done.

`CivicConfirmationPanel(…)`

- `required Widget title`: The outcome: the page's heading, most often a `Text`.
- `Widget? child`: What the reader keeps.

## Its pieces

`CivicDatePart`: `day`, `month`, `year`

`CivicErrorSummaryItem(…)`

- `required String text`: The error, as the field says it.
- `required VoidCallback onPressed`: Takes the reader to the field: request its focus node's focus.
- `Uri? url`: The field's place on the page, as a fragment (`Uri(fragment: 'full-name')`, a public service's `#full-name`): with one, the entry is read as a link to the field (`CivicLink.url`); without one, as a button.
