# Colours, text styles, distances, icons

`theme` is `context.frostedTheme`.

## `FrostedTextTheme`: `theme.textTheme.bodyMedium`

- `displayLarge`: The one large number of a page on a desktop: 96.
- `displayMedium`: The one large number of a page on a phone: 64.
- `displaySmall`: A number in a card: 40.
- `headlineLarge`: A smaller number: 28.
- `headlineMedium`: The title of a page on a desktop: 28.
- `headlineSmall`: The title of a page on a phone, and of a sheet: 20, semibold.
- `titleLarge`: The title of a card: 16, semibold.
- `titleMedium`: The title of a row, an option or a setting: 16.
- `titleSmall`: A small title: 14, semibold.
- `bodyLarge`: Text to read: 16.
- `bodyMedium`: The second line of a row, or a label beside a value: 14.
- `bodySmall`: A note, as the help text of a field: 12.
- `labelLarge`: The label of a button: 14, semibold.
- `labelMedium`: A caption, as above a number or a field: 12.
- `labelSmall`: The label of a chip or a legend: 12.
- `overline`: A small heading with more space between its letters: 12.
- `stat`: A number in a panel, with all digits of equal width: 20.
- `amount`: An amount in a row, with all digits of equal width: 16.
- `amountSmall`: A smaller amount, with all digits of equal width: 14.
- `link`: A link, or an item of the sidebar: 14.
- `tab`: The label of a tab, below its icon: 12.
- `mono`: Numbers to compare or copy, such as that of a card: 14, with all digits of equal width.
- `monoSmall`: The same, smaller: 12.
- `monogram`: The letters of an avatar: 14, semibold.
- `wordmark`: The name of the app in the sidebar: 24, semibold.

## `FrostedColorScheme`: `theme.colorScheme.textSecondary`

- `background`: The page, below the patches of colour.
- `surface`: The colour of a glass card as you see it, but opaque, for places where glass can't be drawn.
- `surfaceAlt`: A second surface, for what is inside a card.
- `surfaceInverse`: A dark surface in light mode and a light one in dark mode, as for a toast.
- `border`: The line between rows and along the sidebar.
- `borderStrong`: A stronger line, as the handle of a sheet.
- `textPrimary`: The most important text, as the title of a row or a number.
- `textSecondary`: Secondary text, as the second line of a row, a label or a link.
- `textTertiary`: The faintest text, as a caption, a note, a tab that isn't selected or the label of an axis.
- `textInverse`: Text on `surfaceInverse`.
- `accent`: The accent colour, for buttons and for controls that are on.
- `onAccent`: Text and icons on `accent`.
- `accentSubtle`: A pale background in the accent colour.
- `accentText`: Text in the accent colour.
- `success`: The colour for success, as a goal that is reached.
- `onSuccess`: Text and icons on `success`.
- `successSubtle`: A pale background for success.
- `warning`: The colour for a warning.
- `warningSubtle`: A pale background for a warning.
- `danger`: The colour for an error and for actions that destroy something.
- `onDanger`: Text and icons on `danger`.
- `dangerSubtle`: A pale background for an error.
- `overlay`: What covers the page behind a sheet, a dialog or a menu.
- `buttonTop`: The colour of a button at the top.
- `buttonBottom`: The colour of a button at the bottom.
- `buttonSheen`: The light line at the top of a button.
- `onButton`: Text and icons on a button.
- `ringInner`: The inner ring of the keyboard focus, in the colour of a surface.
- `ringOuter`: The outer ring of the keyboard focus.
- `moneyIn`: Money received, or a change for the better.
- `moneyInTint`: A pale background for money received.
- `over`: Text for what is wrong or over a budget.
- `overTint`: A pale background for what is wrong or over a budget.
- `cold`: Text for information, and for a frozen card.
- `coldTint`: A pale background for information, and for a frozen card.
- `coldEdge`: The line round information, and round a frozen card.
- `unreadDot`: The dot for something unread.
- `meterTrack`: The track of a meter.
- `paceTick`: The mark for the expected value on a bar.
- `paceTickRing`: The ring round that mark.
- `toggleTrack`: The track of a switch that is off.
- `toggleKnob`: The knob of a switch.
- `controlEdge`: The border of a control where only that shows it, as an empty checkbox or a switch that is off.
- `onChosen`: The text on the background of a selected tab or link; null uses `textPrimary`.
- `onUnreadDot`: The number on the dot for something unread; null uses whichever of `onDanger`, white and the dark text colour is easiest to read.
- `buttonFill`: The gradient of a button, from `buttonTop` to `buttonBottom`.

## `FrostedHues`: `theme.hues.mint`

- `periwinkle`: Periwinkle, the first of the `categories`.
- `orchid`: Orchid, the second of the `categories`.
- `coral`: Coral, the third of the `categories`.
- `apricot`: Apricot, the fourth of the `categories`.
- `lemon`: Lemon, the fifth of the `categories`.
- `mint`: Mint, the sixth of the `categories`.
- `teal`: Teal, the seventh of the `categories`.
- `sky`: Sky, the eighth of the `categories`.
- `cyan`: Cyan to cornflower, the first of the `objects`.
- `seafoam`: Seafoam to aqua, the second of the `objects`.
- `sunset`: Amber to rose, the third of the `objects`.
- `lagoon`: Teal to lavender, the fourth of the `objects`.
- `azure`: Azure, the fifth of the `objects`.
- `lime`: Lime to mint, the sixth of the `objects`.
- `emerald`: Emerald: green to jade, for money received.
- `slate`: Slate: a grey violet, for money that is neither received nor spent.
- `turquoise`: Turquoise to sky.
- `lavender`: Lavender to lilac.
- `iris`: Iris: lavender to rose, for a credit card without a brand of its own.
- `silver`: Silver: a pale grey.
- `categories`: Eight hues for categories, in the order of the colour wheel: periwinkle, orchid, coral, apricot, lemon, mint, teal and sky.
- `objects`: Six hues for things to tell apart, such as accounts or projects: cyan, seafoam, sunset, lagoon, azure and lime.

## `FrostedSpacing`: `FrostedSpacing.s16`

- `s2`: A step of 2.
- `s4`: A step of 4.
- `s6`: A step of 6.
- `s8`: A step of 8.
- `s10`: A step of 10.
- `s12`: A step of 12.
- `s14`: A step of 14.
- `s16`: A step of 16.
- `s20`: A step of 20.
- `s24`: A step of 24.
- `s28`: A step of 28.
- `s32`: A step of 32.
- `s40`: A step of 40.
- `s48`: A step of 48.
- `s56`: A step of 56.
- `s64`: A step of 64.

## `FrostedBreakpoints`: `FrostedBreakpoints.gap(context)`

- `wide`: The width from which the layout is that of a desktop: a sidebar instead of the bar at the bottom, wider margins, larger cards and numbers, and dialogs instead of sheets.
- `medium`: The width from which a window is no longer a phone's.
- `sidebar`: The width of the sidebar on a desktop.
- `columns`: The number of columns of a page on a desktop.
- `hitTargetOf(context)`: The smallest tap target on this platform: that for a finger on Android, iOS and Fuchsia, and that for a mouse on a desktop.
- `touchTargetOf(context)`: The smallest tap target for a finger, on every platform.
- `isWide(context)`: Whether the window has the layout of a desktop.
- `isCompact(context)`: Whether the window is a phone's: narrower than `medium`.
- `gutter(context)`: The margin at the sides of a page: 16, or 32 on a desktop.
- `gap(context)`: The distance between cards: 10, or 16 on a desktop.
- `pad(context)`: The padding of a card: 16, or 20 on a desktop.
- `tileRadius(context)`: The corner radius of a card: 18, or 20 on a desktop, changed by the theme's shapes (`FrostedThemeData.corner`).
- `innerRadius(context)`: The corner radius of a panel inside a card: 10, or 12 on a desktop, changed by the theme's shapes (`FrostedThemeData.corner`).

## `FrostedTone`: `FrostedTone.success`

- `quiet`: Nothing special: grey.
- `info`: Information: blue.
- `success`: Success: green.
- `warning`: A warning: amber.
- `danger`: An error or a loss: red.

## `FrostedGlyphs`: `Icon(FrostedGlyphs.add)`

`roles`, `back`, `close`, `forward`, `more`, `external`, `show`, `hide`, `search`, `clear`, `info`, `success`, `warning`, `danger`, `check`, `pending`, `add`, `remove`, `delete`, `upload`, `share`, `refresh`, `signOut`, `email`, `phone`, `lock`, `key`, `person`, `devices`, `verified`, `location`, `notifications`, `time`, `camera`, `microphone`, `contacts`, `calendar`, `photos`, `arrowDown`, `arrowLeftRight`, `arrowRight`, `send`, `undo`, `redo`, `arrowRightLeft`, `arrowUp`, `arrowUpRight`, `bell`, `bike`, `chartPie`, `chevronDown`, `chevronUp`, `sort`, `grip`, `gripHorizontal`, `play`, `pause`, `command`, `shift`, `option`, `control`, `chevronLeft`, `clock`, `creditCard`, `house`, `landmark`, `piggyBank`, `plane`, `receipt`, `file`, `rotateCw`, `snowflake`, `sparkles`, `split`, `square`, `trendingUp`, `triangle`, `utensils`, `wallet`, `zap`, `book`, `settings`, `heart`, `star`, `edit`, `zoomIn`, `zoomOut`
