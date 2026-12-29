# Words and marks

## `ExpressiveText`

Text in one of Material's type styles, plain or emphasized.

`ExpressiveText(data, …)`

- `String data`: The text.
- `ExpressiveTextRole role = ExpressiveTextRole.body`: The type family.
- `ExpressiveTextSize size = ExpressiveTextSize.medium`: The size within the family.
- `bool emphasized = false`: Whether the emphasized style is used.
- `Color? color`: The colour; the ambient content colour when null.
- `TextAlign? textAlign`: How the lines align.
- `int? maxLines`: The most lines drawn.
- `TextOverflow? overflow`: How overflowing text ends.
- `bool? softWrap`: Whether lines wrap.
- `String? semanticsLabel`: What a screen reader says instead of `data`.

`ExpressiveText.display(…)`: Display text: a short hero number or phrase. Without `role`.

`ExpressiveText.headline(…)`: Headline text: a page's or a section's lead line. Without `role`.

`ExpressiveText.title(…)`: Title text: a row's, a card's or a dialog's title. Without `role`.

`ExpressiveText.body(…)`: Body text: running text. Without `role`.

`ExpressiveText.label(…)`: Label text: a caption, a count, a tag. Without `role`.

## `ExpressiveIcon`

A Material symbol, filled when its part is chosen.

`ExpressiveIcon(icon, …)`

- `IconData icon`: The glyph: one of `ExpressiveSymbols`.
- `bool selected = false`: Whether the glyph is drawn filled.
- `double? size`: The glyph's size; the ambient `IconTheme`'s when null.
- `Color? color`: The glyph's colour; the ambient `IconTheme`'s when null.
- `double? weight`: The stroke weight axis (`wght`, 100–700); the ambient `IconTheme`'s when null.
- `double? grade`: The grade axis (`GRAD`, −25–200); the ambient `IconTheme`'s when null.
- `double? opticalSize`: The optical size axis (`opsz`, 20–48); the ambient `IconTheme`'s when null.
- `String? semanticLabel`: What a screen reader says; nothing when null.

## `ExpressiveAmount`

Money, large or small.

`ExpressiveAmount(text, …)`

- `String text`: The formatted amount (`$1,299.00`, `-€3.50`, `12,50 kr`).
- `ExpressiveAmountSize size = ExpressiveAmountSize.inline`: How large it stands.
- `Color? color`: Its colour; `onSurface` when null.
- `String? was`: The formatted price before, struck through; none when null.
- `String? semanticLabel`: What a screen reader hears; the amount and the old price when null.

## `ExpressiveLoadingIndicator`

The changing shape that shows a short wait.

`ExpressiveLoadingIndicator(…)`

- `double? progress`: The progress 0–1, or null for the indeterminate cycle.
- `bool contained = false`: Whether the shape sits on its container (`ExpressiveLoadingIndicatorTokens.containedContainerColor`, fully round).
- `Color? color`: The shape's colour: `activeIndicatorColor`, or `containedActiveColor` when contained.
- `Color? containerColor`: The container's colour when `contained`.
- `String? semanticLabel`: What a screen reader says the indicator is waiting for.

## `ExpressiveMaterialShapeBorder`

One of Material's 35 shapes as the shape of a part.

`ExpressiveMaterialShapeBorder(shape, …)`

- `ExpressiveMaterialShape shape`: The library shape the border follows.
- `BorderSide side = BorderSide.none`: The border outline's color and weight.

## `ExpressiveGrid`

A grid of cards that takes as many columns as fit.

`ExpressiveGrid(…)`

- `required int itemCount`: How many cells.
- `required IndexedWidgetBuilder itemBuilder`: Builds cell `index`.
- `int columns = 2`: The column count, when `minItemWidth` is null.
- `double? minItemWidth`: The narrowest a cell may be: as many columns as fit.
- `double spacing = ExpressiveSpacing.s8`: The space between cells, both ways.
- `double childAspectRatio = 1`: A cell's width over its height.
- `double? itemHeight`: A fixed cell height, over `childAspectRatio`.
- `EdgeInsetsGeometry? padding`: Padding around the grid.
- `ScrollController? controller`: The scroll controller.
- `bool shrinkWrap = false`: Whether the grid sizes to its content (inside another scroll view).
- `ScrollPhysics? physics`: The scroll physics; not scrollable itself when `shrinkWrap` and null.

## Its pieces

`ExpressiveAmountSize`: `inline`, `title`, `display`

`ExpressiveMaterialShape`: `circle`, `square`, `slanted`, `arch`, `fan`, `arrow`, `semiCircle`, `oval`, `pill`, `triangle`, `diamond`, `clamShell`, `pentagon`, `gem`, `sunny`, `verySunny`, `cookie4Sided`, `cookie6Sided`, `cookie7Sided`, `cookie9Sided`, `cookie12Sided`, `ghostish`, `clover4Leaf`, `clover8Leaf`, `burst`, `softBurst`, `boom`, `softBoom`, `flower`, `puffy`, `puffyDiamond`, `pixelCircle`, `pixelTriangle`, `bun`, `heart`

`ExpressiveTextRole`: `display`, `headline`, `title`, `body`, `label`

`ExpressiveTextSize`: `large`, `medium`, `small`
