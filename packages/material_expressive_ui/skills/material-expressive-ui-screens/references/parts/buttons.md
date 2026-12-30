# Buttons

## `ExpressiveButton`

The common button in one of five kinds and five sizes.

## `ExpressiveOutlinedButton`

A button of middle weight, with an outline.

`ExpressiveOutlinedButton(…)`

- `required Widget child`: The label (Material's `child`): an action's meaning.
- `VoidCallback? onPressed`: What a tap does; the button is disabled when null.
- `bool busy = false`: Waiting on its own action: the label gives way to a loading indicator in the label's colour, the button keeps its size and its colours, and a press does nothing.
- `ExpressiveButtonSize size = ExpressiveButtonSize.small`: The size: its height, padding, icon, type and pressed shape.
- `ExpressiveButtonShape shape = ExpressiveButtonShape.round`: Round or square at rest.
- `Widget? icon`: A leading icon (one of `ExpressiveSymbols`).
- `Widget? leading`: A widget before the label, for the one thing an icon cannot say.
- `Widget? trailingIcon`: A trailing icon.
- `bool expand = false`: Fill the available width: a phone's sticky bottom action, a form column's own action as wide as its fields at every window width.
- `String? semanticLabel`: What a screen reader says instead of `child`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `ExpressiveTextButton`

The least of a page's buttons.

`ExpressiveTextButton(…)`

- `required Widget child`: The label (Material's `child`): an action's meaning.
- `VoidCallback? onPressed`: What a tap does; the button is disabled when null.
- `bool busy = false`: Waiting on its own action: the label gives way to a loading indicator in the label's colour, the button keeps its size and its colours, and a press does nothing.
- `ExpressiveButtonSize size = ExpressiveButtonSize.small`: The size: its height, padding, icon, type and pressed shape.
- `ExpressiveButtonShape shape = ExpressiveButtonShape.round`: Round or square at rest.
- `Widget? icon`: A leading icon (one of `ExpressiveSymbols`).
- `Widget? leading`: A widget before the label, for the one thing an icon cannot say.
- `Widget? trailingIcon`: A trailing icon.
- `bool expand = false`: Fill the available width: a phone's sticky bottom action, a form column's own action as wide as its fields at every window width.
- `String? semanticLabel`: What a screen reader says instead of `child`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `ExpressiveFabMenu`

A floating button that opens into a few related acts.

`ExpressiveFabMenu(…)`

- `required Widget icon`: The closed toggle's glyph (`add`, `edit`).
- `required List<ExpressiveFabMenuItem> items`: The actions, top to bottom (Material's guidance: 2–5).
- `String? semanticLabel`: What a screen reader says for the toggle (`Create`).
- `Widget closeIcon = const ExpressiveGlyph(RawGlyph.close)`: The open toggle's glyph.
- `bool? expanded`: Whether the menu is open, when controlled.
- `bool initiallyExpanded = false`: Whether an uncontrolled menu starts open.
- `ValueChanged<bool>? onExpandedChanged`: Told when the toggle or an item asks to open or close the menu.
- `ExpressiveFabSize size = ExpressiveFabSize.standard`: The closed toggle's size (56, 80 or 96dp); open, it is always the 56dp close button.
- `ExpressiveFabMenuColor color = ExpressiveFabMenuColor.primary`: The colour family.
- `CrossAxisAlignment alignment = CrossAxisAlignment.end`: How the items and the toggle align: end (Compose's default), center or start.
- `bool padded = true`: Whether the menu keeps Compose's own padding (16dp either side and below the toggle).
- `bool overlayItems = false`: Whether the items open in the route's overlay, anchored above the toggle, rather than in the menu's own box.
- `bool scrim = false`: Whether the open menu dims the screen behind it: the scrim role at the scrim's opacity (`ExpressiveScrimTokens`), fading on the toggle's spring, with a tap on it closing the menu.
- `Key? buttonKey`: A key set on the toggle's hit target (a walkthrough's).
- `ExpressiveComponentThemeData? itemStyle`: Visual overrides shared by the menu's text pills.

## `ExpressiveToggleButton`

A button that stays on or off.

`ExpressiveToggleButton(…)`

- `required bool value`: Whether the button is on.
- `required ValueChanged<bool>? onChanged`: Told the new state on a tap; the button is disabled when null.
- `required Widget label`: The label.
- `ExpressiveToggleButtonKind kind = ExpressiveToggleButtonKind.filled`: The kind.
- `ExpressiveButtonSize size = ExpressiveButtonSize.small`: The size.
- `ExpressiveButtonShape shape = ExpressiveButtonShape.round`: Round or square at rest; it checks to the other.
- `Widget? icon`: A leading icon, drawn filled while checked.
- `ExpressiveToggleButtonColors? colors`: Colours in place of the kind's (Compose's `colors`).
- `ExpressivePressShapes? shapes`: Shapes in place of the size's (a connected group's position shapes).
- `bool expand = false`: Fill the available width, as wide as a form column's fields at every window width.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`ExpressiveButtonKind`: `filled`, `tonal`, `outlined`, `elevated`, `text`

`ExpressiveButtonShape`: `round`, `square`

`ExpressiveButtonSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

`ExpressiveComponentThemeData(…)`

- `WidgetStateProperty<Color?>? backgroundColor`: The container colour, as `ButtonStyle.backgroundColor`.
- `WidgetStateProperty<Color?>? foregroundColor`: The content colour (label, icons), as `ButtonStyle.foregroundColor`.
- `WidgetStateProperty<Color?>? outline`: The outline colour when no explicit side is supplied.
- `WidgetStateProperty<Color?>? overlayColor`: The state layer's colour (hover, focus, press), as `ButtonStyle.overlayColor`.
- `WidgetStateProperty<BorderSide?>? side`: The outline stroke.
- `WidgetStateProperty<OutlinedBorder?>? shape`: The outline; any Flutter OutlinedBorder is accepted.
- `WidgetStateProperty<RawCorners?>? corners`: The part's own corners: a step of the theme's scale at each corner (ui_core's `RawCorners`), start and end as the text reads, drawn as given.
- `WidgetStateProperty<EdgeInsetsGeometry?>? padding`: The foregroundColor padding before the outline safe inset.
- `WidgetStateProperty<Size?>? minimumSize`: The minimum visual size; touch targets keep their minimum size.
- `WidgetStateProperty<TextStyle?>? textStyle`: The foregroundColor text style.
- `WidgetStateProperty<double?>? iconSize`: The foregroundColor icon size.
- `WidgetStateProperty<Color?>? iconColor`: The glyphs' colour, where it differs from `foregroundColor`, as `ButtonStyle.iconColor`; null: `foregroundColor`'s.
- `WidgetStateProperty<BorderRadiusGeometry?>? borderRadius`: Each corner's radius, drawn in the theme's corner style (`shapeScheme.corners.style`), every corner free and drawn as given.
- `WidgetStateProperty<Size?>? maximumSize`: The most size of the container, as `ButtonStyle.maximumSize`; `Size.infinite` or null: no most.
- `WidgetStateProperty<Size?>? fixedSize`: The container's size, held between `minimumSize` and `maximumSize`, as `ButtonStyle.fixedSize`: an infinite side is the least on that side.
- `AlignmentGeometry? alignment`: Where the content stands in the container when the container is larger than it (a `minimumSize` or `fixedSize` past the content), for every state.
- `WidgetStateProperty<MouseCursor?>? mouseCursor`: The cursor over the part; a `WidgetStateMouseCursor` resolves per state as well.
- `WidgetStateProperty<double?>? elevation`: The shadow's elevation, in dp, as `ButtonStyle.elevation`: drawn as the theme draws elevation (its `shapeScheme.depth` scales it), and springing between states as the part's own does.
- `WidgetStateProperty<List<BoxShadow>?>? shadows`: Raw shadows round the container, drawn as given in place of the elevation's.
- `Size? tapTargetSize`: The least area a tap reaches round the container, for every state: `Size.zero` hugs the container (Material's shrink-wrap), null takes the minimum of the nearest `RawTapTargetScope` (48 × 48 under the theme, Compose's `minimumInteractiveComponentSize`).
- `RawMotion? motion`: How the part moves between its states (its shape, colours and elevation), for every state: a spring (`RawMotion.spring`), a duration on a curve (`RawMotion.timed`, or `RawMotion.fromAnimationStyle` of a Flutter `AnimationStyle`), or `RawMotion.none`; null takes the theme's springs.
- `RawStyleWidgetBuilder? backgroundBuilder`: Drawn under the part's content, inside its outline, as `ButtonStyle.backgroundBuilder`: `child` is null, the container's fill being drawn by the part.
- `RawStyleWidgetBuilder? foregroundBuilder`: Drawn over or round the part's content, as `ButtonStyle.foregroundBuilder`: `child` is the content.

`ExpressiveComponentThemeData.layered(…)`: `layers` in priority order, as one style: each property is the first layer's that resolves to a value for the states at hand, as ui_core's `RawStyle.layered`. Also takes `List<ExpressiveComponentThemeData?> layers`. Without `backgroundColor`, `foregroundColor`, `outline`, `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`, `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`, `fixedSize`, `alignment`, `mouseCursor`, `elevation`, `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder`, `foregroundBuilder`.

`ExpressiveFabMenuColor`: `primary`, `secondary`, `tertiary`, `vibrant`

`ExpressiveFabMenuItem(…)`

- `required Widget icon`: The glyph: one of `ExpressiveSymbols`.
- `required Widget label`: The action (`Photo`, `Voice note`).
- `required void Function(BuildContext) onPressed`: What a tap does, run with the menu's context; the menu then closes.

`ExpressiveFabSize`: `standard`, `medium`, `large`

`ExpressiveOuterCorners(…)`

- `bool topStart = true`: Whether the start top corner takes the override.
- `bool topEnd = true`: Whether the end top corner takes the override.
- `bool bottomStart = true`: Whether the start bottom corner takes the override.
- `bool bottomEnd = true`: Whether the end bottom corner takes the override.

`ExpressivePressRole`: `button`, `toggle`, `tab`, `checkbox`, `radio`, `link`, `none`

`ExpressivePressShapes(…)`

- `required OutlinedBorder shape`: The shape at rest.
- `OutlinedBorder? pressed`: The shape while pressed; `shape` when null.
- `OutlinedBorder? selected`: The shape while selected (checked); `shape` when null.
- `OutlinedBorder? focused`: The shape while focused from the keyboard; `shape` when null.
- `OutlinedBorder? hovered`: The shape while a pointer hovers it; `shape` when null.

`ExpressivePressShapes.all(…)`: One shape in every state: no morph. Without `pressed`, `selected`, `focused`, `hovered`.

`ExpressiveToggleButtonColors(…)`

- `Color? container`: The container while unchecked.
- `Color? content`: The label and icon while unchecked.
- `Color? checkedContainer`: The container while checked.
- `Color? checkedContent`: The label and icon while checked.

`ExpressiveToggleButtonKind`: `filled`, `elevated`, `tonal`, `outlined`
