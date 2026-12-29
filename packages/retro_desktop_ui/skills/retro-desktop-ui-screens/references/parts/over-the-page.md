# Over the page

## `showRetroDesktopDialog`

Opens a dialog and waits for its answer.

`showRetroDesktopDialog<T>(context, …)` gives `Future<T?>`: Opens a dialog, returning the value supplied to Navigator.pop.

- `BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `bool? escapeDismissible`
- `bool useRootNavigator = true`
- `String? closeLabel`

## `RetroDesktopDialogAction`

One button of a dialog and the answer it gives.

`RetroDesktopDialogAction<T>(label, …)`

- `Widget label`: The visible or accessible name of this part.
- `T? value`: The current value to display or edit.
- `VoidCallback? onPressed`
- `bool enabled = true`: Whether the part accepts user interaction.
- `bool isDefaultAction = false`: Whether this action receives the primary emphasis.
- `bool isDestructiveAction = false`: Whether the action destroys something (Discard, Don't Save): it carries the stop sign before its text, as a destructive `RetroDesktopButton` does, and stands apart at the row's start, as the period's alerts set Don't Save, so it never reads as Cancel beside it.

## `RetroDesktopAlert`

A warning with an icon, a line and its buttons, in a page or a dialog.

`RetroDesktopAlert(…)`

- `required Widget title`: The heading displayed above the content.
- `Widget? body`: The main content shown beneath the heading.
- `Widget icon = const RetroDesktopGlyph(RawGlyph.warning)`: The glyph shown with the content.
- `Widget? meta`: Secondary information displayed with the main content.
- `List<Widget> actions = const []`: The actions displayed after the content.
- `bool liveRegion = true`: Whether changes are announced as a live region.
- `Widget? mark`: An identifying glyph or caller-supplied widget.
- `bool floating = true`: Whether it stands as a window of its own, casting a window's hard shadow.

## `showRetroDesktopBottomSheet`

Opens a sheet.

`showRetroDesktopBottomSheet<T>(context, …)` gives `Future<T?>`: Opens a bottom sheet: on a phone it stands on the shell's strip and a page's foot, or on the keyboard, and a drag down closes it; on a desk the same panel opens as a window a third of the way down the display, as an alert does.

- `BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `bool? escapeDismissible`
- `bool useRootNavigator = true`
- `String? closeLabel`
