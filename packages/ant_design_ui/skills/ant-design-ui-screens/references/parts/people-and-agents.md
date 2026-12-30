# People and agents

## `AntSender`

The field where someone writes to a person or an agent.

`AntSender(…)`

- `required ValueChanged<String>? onSubmitted`: Called with the text on Enter and on a press of the button, and the field is empty again; null turns it off.
- `required String sendLabel`: What a screen reader calls the button that sends.
- `bool isGenerating = false`: Whether an answer is being written: a line runs round the button, which stops it while the field is empty.
- `VoidCallback? onStop`: Stops the answer.
- `String? stopLabel`: What a screen reader calls the button that stops.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? hintText`: Shown while it is empty.
- `Widget? leading`: What stands before the text: a sign, a button.
- `Widget? attachments`: What goes with the text, over it.
- `List<Widget> actions = const []`: Buttons under the text, at its start; the one that sends then stands in their line.
- `int maxLines = 8`: How many lines show before the text scrolls.
- `String? suggestion`: How the text could read: what it has beyond the text typed stands after the cursor in grey.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: What a screen reader calls it; the `hintText` when null.

## `AntContextMenu`

Commands on a right click or a long press.

`AntContextMenu(…)`

- `required List<AntDropdownItem> items`: What can be done.
- `String? semanticLabel`: The name for a screen reader.
- `required Widget child`: What it is about.

## Its pieces

`AntDropdownItem(…)`

- `required String label`: The item's name: what the item builder paints when `labelWidget` is null, and what type-ahead matches.
- `String? description`: A line under the label that says more.
- `Widget? icon`
- `String? extra`
- `bool? checked`: Its check, for an item that toggles; null: none.
- `List<RawMenuEntry>? children`: Its submenu's items; null: it is a command.
- `bool danger = false`
- `VoidCallback? onPressed`: Runs it, after its menus closed.
- `bool closesMenu = true`: Whether the list closes as the action is chosen.

`AntDropdownItem.header(…)`: The name of the actions under it. Without `description`, `icon`, `extra`, `checked`, `children`, `danger`, `onPressed`, `closesMenu`.

`AntDropdownItem.divider(…)`: A line between two groups of actions. Without `label`, `description`, `icon`, `extra`, `checked`, `children`, `danger`, `onPressed`, `closesMenu`.
