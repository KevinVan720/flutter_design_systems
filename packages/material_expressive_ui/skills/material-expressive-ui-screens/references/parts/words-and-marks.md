# Words and marks

## `ExpressiveText`

Text in one of Material's type styles, plain or emphasized.

`ExpressiveText(data, …)`

- `String data`: The text.
- `ExpressiveTextRole role = ExpressiveTextRole.body`: What it is for.
- `ExpressiveTextSize size = ExpressiveTextSize.medium`: The size.
- `bool emphasized = false`: Whether it stands out, with heavier letters.
- `Color? color`: The colour; when null, that of the text around it.
- `TextAlign? textAlign`: How the lines are aligned.
- `int? maxLines`: The most lines; null for no limit.
- `TextOverflow? overflow`: What happens to text that doesn't fit.
- `bool? softWrap`: Whether long lines wrap.
- `String? semanticsLabel`: What a screen reader reads in place of the text.

`ExpressiveText.display(…)`: A number or a short text that leads a page. Without `role`.

`ExpressiveText.headline(…)`: The heading of a page or a section. Without `role`.

`ExpressiveText.title(…)`: The title of a row, a card or a dialog. Without `role`.

`ExpressiveText.body(…)`: Text to read. Without `role`.

`ExpressiveText.label(…)`: A label or a small note. Without `role`.

## `ExpressiveIcon`

A Material symbol, filled when its part is chosen.

`ExpressiveIcon(icon, …)`

- `IconData icon`: The icon, one of `ExpressiveSymbols`.
- `bool selected = false`: Whether it is filled.
- `double? size`: The size; that of the `IconTheme` when null.
- `Color? color`: The colour; that of the `IconTheme` when null.
- `double? weight`: How thick its lines are, from 100 to 700; that of the `IconTheme` when null.
- `double? grade`: A finer change of the thickness, from -25 to 200; that of the `IconTheme` when null.
- `double? opticalSize`: The size it was drawn for, from 20 to 48; that of the `IconTheme` when null.
- `String? semanticLabel`: The name for a screen reader; null when it needs none.

## `ExpressiveAmount`

Money, large or small.

`ExpressiveAmount(text, …)`

- `String text`: The amount as text, such as `$1,299.00` or `12,50 kr`.
- `ExpressiveAmountSize size = ExpressiveAmountSize.inline`: Its size.
- `Color? color`: The colour; the theme's when null.
- `String? was`: The old price, struck through; null for none.
- `String? semanticLabel`: What a screen reader reads; when null, the amount and the old price.

## `ExpressiveLoadingIndicator`

The changing shape that shows a short wait.

`ExpressiveLoadingIndicator(…)`

- `double? progress`: How much is done, from 0 to 1; null when that isn't known.
- `bool contained = false`: Whether it has a round background.
- `Color? color`: The colour; the theme's when null.
- `Color? containerColor`: The colour of the background; the theme's when null.
- `String? semanticLabel`: The name for a screen reader.

## `ExpressiveMaterialShapeBorder`

One of Material's 35 shapes as the shape of a part.

`ExpressiveMaterialShapeBorder(shape, …)`

- `ExpressiveMaterialShape shape`: The shape.
- `BorderSide side = BorderSide.none`: The border outline's color and weight.

## `ExpressiveGrid`

A grid of cards that takes as many columns as fit.

`ExpressiveGrid(…)`

- `required int itemCount`: How many cells there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds the cell with this index.
- `int columns = 2`: The number of columns, when there is no `minItemWidth`.
- `double? minItemWidth`: The least width of a cell; there are as many columns as fit.
- `double spacing = ExpressiveSpacing.s8`: The space between the cells.
- `double childAspectRatio = 1`: The width of a cell divided by its height.
- `double? itemHeight`: The height of a cell, in place of `childAspectRatio`.
- `EdgeInsetsGeometry? padding`: The space around the grid.
- `ScrollController? controller`: The scroll controller.
- `bool shrinkWrap = false`: Whether it is as high as its cells and doesn't scroll by itself.
- `ScrollPhysics? physics`: How it scrolls.

## Its pieces

`ExpressiveAmountSize`: `inline`, `title`, `display`

`ExpressiveMaterialShape`: `circle`, `square`, `slanted`, `arch`, `fan`, `arrow`, `semiCircle`, `oval`, `pill`, `triangle`, `diamond`, `clamShell`, `pentagon`, `gem`, `sunny`, `verySunny`, `cookie4Sided`, `cookie6Sided`, `cookie7Sided`, `cookie9Sided`, `cookie12Sided`, `ghostish`, `clover4Leaf`, `clover8Leaf`, `burst`, `softBurst`, `boom`, `softBoom`, `flower`, `puffy`, `puffyDiamond`, `pixelCircle`, `pixelTriangle`, `bun`, `heart`

`ExpressiveTextRole`: `display`, `headline`, `title`, `body`, `label`

`ExpressiveTextSize`: `large`, `medium`, `small`
