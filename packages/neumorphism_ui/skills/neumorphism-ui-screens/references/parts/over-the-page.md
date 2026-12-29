# Over the page

## `showNeumorphicDialog`

Opens a dialog and waits for its answer.

`showNeumorphicDialog<T>(context, …)` gives `Future<T?>`: Raises a soft dialog on ui_core's dialog route (`RawModalDialogRoute`): it rises and fades in on a spring as long as the theme's raise, Escape, back or its dismissible scrim close it, Tab stays inside it, the focus goes back to its opener, and a screen reader hears a dialog named by `NeumorphicDialog`'s title.

- `BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `bool useRootNavigator = true`
- `String? closeLabel`

## `NeumorphicActionSheet`

What can be done to one thing, from the foot of a phone.

`NeumorphicActionSheet<T>(…)`

- `required List<NeumorphicActionSheetAction<T>> actions`: The choices, in order.
- `required ValueChanged<T> onSelected`: Called with the chosen action's value.
- `Widget? title`: A heading: what the actions act on.
- `Widget? message`: A line more under the heading.
- `VoidCallback? onCancel`: Called by Cancel; null: no Cancel.
- `Widget? cancelLabel`: Cancel's text; null: the localized Cancel.

## `NeumorphicSheet`

A panel at one side of the page.

`NeumorphicSheet(…)`

- `required Widget title`: The heading, also what a screen reader calls the panel.
- `required Widget child`: The body; it scrolls when taller than the panel.
- `List<Widget> actions = const []`: The actions at the panel's foot.
- `VoidCallback? onClose`: The close action; null leaves it out.

## `NeumorphicContextMenu`

Commands on a right click or a long press.

`NeumorphicContextMenu(…)`

- `required List<RawMenuEntry> menuChildren`: The menu's rows: commands, checks, submenus and dividers.
- `required Widget child`: The region that opens it.
- `String? semanticLabel`: What a screen reader calls the menu; null: none.
- `String? regionLabel`: What a screen reader calls the region the menu opens over, for a `child` of several parts each heard inside it; null: the words of the parts in it.
- `bool mergeSemantics = false`: Whether `child` and the menu's "Show menu" are heard as one node, the child's words and actions with the menu's: for a child that is one thing (a message, a file's tile).
- `MenuController? controller`: Opens it at a point of `child` from outside (`open(position:)`) and closes it; null: it makes its own.
- `ValueChanged<bool>? onOpenChanged`: Told when it opens (true) and when it has closed (false).

## Its pieces

`NeumorphicActionSheetAction<T>(value, …)`

- `T value`: What choosing it returns.
- `required Widget label`: Its text.
- `Widget? icon`: A glyph before its text.
- `bool destructive = false`: Whether it destroys something: a warning mark after its text, and it stands last before Cancel.
- `bool enabled = true`: Whether it can be chosen now.
