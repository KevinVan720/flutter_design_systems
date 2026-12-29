# Over the page

## `showPixelDialog`

Opens a dialog and waits for its answer.

`showPixelDialog<T>(…)` gives `Future<T?>`: Shows `builder`'s dialog over a dithered scrim (never a tinted veil), unrolling from a bar to its full height in four frames (at once under Reduce Motion).

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`
- `String? semanticLabel`

## `PixelSheet`

The panel of a bottom sheet.

`PixelSheet(…)`

- `required Widget child`: What it holds.
- `Widget? title`: Its title: usually a `Text`.
- `List<Widget> footer = const []`: Its buttons, the main one last.
- `VoidCallback? onClose`: The close key's press; null, no close key.
- `ScrollController? scrollController`: The scroll controller of `child`'s scroll view, which a sheet's drag hands over to.

## `PixelSideSheet`

The panel of a side sheet.

`PixelSideSheet(…)`

- `required Widget child`: What it holds.
- `Widget? title`: Its title: usually a `Text`.
- `List<Widget> footer = const []`: Its buttons, the main one last.
- `VoidCallback? onClose`: The close key's press; null, no close key.
- `RawSheetEdge edge = RawSheetEdge.end`: The screen's edge it stands at, in reading order.

## `PixelContextMenu`

Commands on a right click or a long press.

`PixelContextMenu(…)`

- `required List<RawMenuEntry> entries`: Its rows, dividers and submenus.
- `required Widget child`: The region that opens it.
- `String? semanticLabel`: What a screen reader calls the region.
