# Colours, text styles, distances, icons

`theme` is `CarbonTheme.of(context)`.

## `CarbonTextTheme`: `theme.textTheme.bodyCompact01`

- `label01`: A field's label, a tag's words, a caption (12/16). (`label-01`)
- `label02`: A larger label (14/18). (`label-02`)
- `helperText01`: Help under a field (12/16). (`helper-text-01`)
- `helperText02`: Larger help (14/18). (`helper-text-02`)
- `legal01`: Legal words (12/16). (`legal-01`)
- `legal02`: Larger legal words (14/18). (`legal-02`)
- `bodyCompact01`: A key's, a tab's, a menu row's or a field's words: one line (14/18). (`body-compact-01`)
- `bodyCompact02`: One line at 16 (16/22). (`body-compact-02`)
- `body01`: Words to read (14/20). (`body-01`)
- `body02`: Words to read at 16 (16/24). (`body-02`)
- `code01`: Code, in Plex Mono (12/16). (`code-01`)
- `code02`: Code at 14, in Plex Mono (14/20). (`code-02`)
- `headingCompact01`: A heading on one line: a tile's or a section's name (14/18, semibold). (`heading-compact-01`)
- `headingCompact02`: A heading on one line at 16 (16/22, semibold). (`heading-compact-02`)
- `heading01`: A small heading (14/20, semibold). (`heading-01`)
- `heading02`: A heading (16/24, semibold). (`heading-02`)
- `heading03`: A modal's, a card's or a top bar's name (20/28). (`heading-03`)
- `heading04`: A page's name (28/36). (`heading-04`)
- `heading05`: A large page name (32/40). (`heading-05`)
- `heading06`: A display line (42/50, light). (`heading-06`)
- `heading07`: The largest display line (54/64, light). (`heading-07`)
- `typeface`: The surface every style but code is set in: its family, fallbacks and cap height.
- `monoTypeface`: The surface code is set in.
- `textCapHeightFactor`: The surface's capitals over its size, for `RawCapCenter`: its cap height, else IBM Plex Sans's.
- `typefaces`: The surfaces `CarbonTheme` lists in its `RawTypefaceScope`, so a label centres by the capitals Carbon measured.
- `touch`: This scale at a phone's reading size: `bodyCompact01`, `body01`, `headingCompact01` and `heading01` at their 16 px steps (`bodyCompact02`, `body02`, `headingCompact02`, `heading02`); the rest as they are.

## `CarbonColors`: `theme.colors.textSecondary`

`brightness`, `background`, `backgroundActive`, `backgroundBrand`, `backgroundHover`, `backgroundInverse`, `backgroundInverseHover`, `backgroundSelected`, `backgroundSelectedHover`, `borderDisabled`, `borderInteractive`, `borderInverse`, `borderStrong01`, `borderStrong02`, `borderStrong03`, `borderSubtle00`, `borderSubtle01`, `borderSubtle02`, `borderSubtle03`, `borderSubtleSelected01`, `borderSubtleSelected02`, `borderSubtleSelected03`, `borderTile01`, `borderTile02`, `borderTile03`, `field01`, `field02`, `field03`, `fieldHover01`, `fieldHover02`, `fieldHover03`, `focus`, `focusInset`, `focusInverse`, `highlight`, `iconDisabled`, `iconInteractive`, `iconInverse`, `iconOnColor`, `iconOnColorDisabled`, `iconPrimary`, `iconSecondary`, `interactive`, `layer01`, `layer02`, `layer03`, `layerAccent01`, `layerAccent02`, `layerAccent03`, `layerAccentActive01`, `layerAccentActive02`, `layerAccentActive03`, `layerAccentHover01`, `layerAccentHover02`, `layerAccentHover03`, `layerActive01`, `layerActive02`, `layerActive03`, `layerBackground01`, `layerBackground02`, `layerBackground03`, `layerHover01`, `layerHover02`, `layerHover03`, `layerSelected01`, `layerSelected02`, `layerSelected03`, `layerSelectedDisabled`, `layerSelectedHover01`, `layerSelectedHover02`, `layerSelectedHover03`, `layerSelectedInverse`, `linkInverse`, `linkInverseActive`, `linkInverseHover`, `linkInverseVisited`, `linkPrimary`, `linkPrimaryHover`, `linkSecondary`, `linkVisited`, `overlay`, `shadow`, `skeletonBackground`, `skeletonElement`, `supportCautionMajor`, `supportCautionMinor`, `supportCautionUndefined`, `supportError`, `supportErrorInverse`, `supportInfo`, `supportInfoInverse`, `supportSuccess`, `supportSuccessInverse`, `supportWarning`, `supportWarningInverse`, `textDisabled`, `textError`, `textHelper`, `textInverse`, `textOnColor`, `textOnColorDisabled`, `textPlaceholder`, `textPrimary`, `textSecondary`, `toggleOff`, `buttonDangerActive`, `buttonDangerHover`, `buttonDangerPrimary`, `buttonDangerSecondary`, `buttonDisabled`, `buttonPrimary`, `buttonPrimaryActive`, `buttonPrimaryHover`, `buttonSecondary`, `buttonSecondaryActive`, `buttonSecondaryHover`, `buttonSeparator`, `buttonTertiary`, `buttonTertiaryActive`, `buttonTertiaryHover`, `tagBackgroundBlue`, `tagBackgroundCoolGray`, `tagBackgroundCyan`, `tagBackgroundGray`, `tagBackgroundGreen`, `tagBackgroundMagenta`, `tagBackgroundPurple`, `tagBackgroundRed`, `tagBackgroundTeal`, `tagBackgroundWarmGray`, `tagBorderBlue`, `tagBorderCoolGray`, `tagBorderCyan`, `tagBorderGray`, `tagBorderGreen`, `tagBorderMagenta`, `tagBorderPurple`, `tagBorderRed`, `tagBorderTeal`, `tagBorderWarmGray`, `tagColorBlue`, `tagColorCoolGray`, `tagColorCyan`, `tagColorGray`, `tagColorGreen`, `tagColorMagenta`, `tagColorPurple`, `tagColorRed`, `tagColorTeal`, `tagColorWarmGray`, `tagHoverBlue`, `tagHoverCoolGray`, `tagHoverCyan`, `tagHoverGray`, `tagHoverGreen`, `tagHoverMagenta`, `tagHoverPurple`, `tagHoverRed`, `tagHoverTeal`, `tagHoverWarmGray`, `notificationActionHover`, `notificationActionTertiaryInverse`, `notificationActionTertiaryInverseActive`, `notificationActionTertiaryInverseHover`, `notificationActionTertiaryInverseText`, `notificationActionTertiaryInverseTextOnColorDisabled`, `notificationBackgroundError`, `notificationBackgroundInfo`, `notificationBackgroundSuccess`, `notificationBackgroundWarning`, `contentSwitcherBackground`, `contentSwitcherBackgroundHover`, `contentSwitcherSelected`

## `CarbonSpacing`: `CarbonSpacing.spacing05`

- `spacing01`: 2 (`spacing-01`).
- `spacing02`: 4 (`spacing-02`).
- `spacing03`: 8 (`spacing-03`).
- `spacing04`: 12 (`spacing-04`).
- `spacing05`: 16 (`spacing-05`).
- `spacing06`: 24 (`spacing-06`).
- `spacing07`: 32 (`spacing-07`).
- `spacing08`: 40 (`spacing-08`).
- `spacing09`: 48 (`spacing-09`).
- `spacing10`: 64 (`spacing-10`).
- `spacing11`: 80 (`spacing-11`).
- `spacing12`: 96 (`spacing-12`).
- `spacing13`: 160 (`spacing-13`).
- `pageMargin(width)`: A page's margin for a window `width` wide: 16 below Carbon's `md` breakpoint (672), 32 from it.

## `CarbonTone`: `CarbonTone.success`

- `neutral`: A plain fact.
- `info`: Something to know.
- `success`: Done, well.
- `warning`: Needs a look.
- `danger`: Wrong, or lost.

## `CarbonTagType`: `CarbonTagType.blue`

- `red`: `red`: errors, critical or urgent things.
- `magenta`: `magenta`.
- `purple`: `purple`: special status, priority.
- `blue`: `blue`: information.
- `cyan`: `cyan`.
- `teal`: `teal`.
- `green`: `green`: success, approved, active.
- `gray`: `gray`: Carbon's default; neutral.
- `coolGray`: `cool-gray`.
- `warmGray`: `warm-gray`.
- `highContrast`: `high-contrast`: `background-inverse` with `text-inverse`.
- `outline`: `outline`: the page's background ringed in `background-inverse`.

## `CarbonIcons`: `CarbonIcon(CarbonIcons.add)`

`add`, `addAlt`, `archive`, `arrowDown`, `arrowLeft`, `arrowRight`, `arrowUp`, `arrowUpRight`, `arrowsHorizontal`, `arrowsVertical`, `asleep`, `attachment`, `book`, `bookmark`, `bookmarkAdd`, `bookmarkFilled`, `calendar`, `camera`, `caretDown`, `catalog`, `chartColumn`, `chat`, `checkbox`, `checkboxChecked`, `checkmark`, `checkmarkFilled`, `checkmarkOutline`, `chevronDown`, `chevronLeft`, `chevronRight`, `chevronSort`, `chevronUp`, `circleDash`, `close`, `closeFilled`, `closeOutline`, `column`, `copy`, `dashboard`, `dataTable`, `document`, `download`, `draggable`, `earth`, `edit`, `email`, `error`, `errorFilled`, `favorite`, `filter`, `filterRemove`, `flag`, `folder`, `folderMoveTo`, `grid`, `headphones`, `help`, `helpFilled`, `home`, `image`, `inProgress`, `incomplete`, `information`, `informationFilled`, `informationSquareFilled`, `keyboard`, `launch`, `light`, `link`, `list`, `listChecked`, `location`, `locked`, `login`, `logout`, `mailAll`, `menu`, `microphone`, `misuse`, `noImage`, `notebook`, `notification`, `overflowMenuHorizontal`, `overflowMenuVertical`, `pause`, `phone`, `pin`, `play`, `printer`, `radioButton`, `redo`, `renew`, `reset`, `save`, `search`, `send`, `settings`, `settingsAdjust`, `share`, `star`, `subtract`, `subtractAlt`, `switcher`, `tablet`, `tag`, `tagGroup`, `task`, `time`, `timer`, `trashCan`, `trophy`, `unlocked`, `upToTop`, `upload`, `user`, `userAvatar`, `userMultiple`, `view`, `viewOff`, `warning`, `warningAlt`, `warningAltFilled`, `warningFilled`, `wifiOff`
