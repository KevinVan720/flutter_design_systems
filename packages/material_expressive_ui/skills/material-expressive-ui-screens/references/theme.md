# Colours, text styles, distances, icons

`theme` is `context.expressiveTheme`.

## `ExpressiveTextTheme`: `theme.type.bodyMedium`

- `display`: The typeface of the display and headline styles: Roboto Flex (`robotoFlex`) unless the app gives its own.
- `text`: The typeface of the title, body and label styles, as `display` is for the display and headline ones.
- `typefaces`: The typefaces in use, as the theme's `RawTypefaceScope` lists them: what centres each label by its own capitals.
- `languageHeight`: The language-height category the line heights follow.
- `displayLarge`: Display, large.
- `displayMedium`: Display, medium.
- `displaySmall`: Display, small.
- `headlineLarge`: Headline, large.
- `headlineMedium`: Headline, medium.
- `headlineSmall`: Headline, small.
- `titleLarge`: Title, large.
- `titleMedium`: Title, medium.
- `titleSmall`: Title, small.
- `bodyLarge`: Body, large.
- `bodyMedium`: Body, medium.
- `bodySmall`: Body, small.
- `labelLarge`: Label, large.
- `labelMedium`: Label, medium.
- `labelSmall`: Label, small.
- `displayLargeEmphasized`: Display, large, emphasized.
- `displayMediumEmphasized`: Display, medium, emphasized.
- `displaySmallEmphasized`: Display, small, emphasized.
- `headlineLargeEmphasized`: Headline, large, emphasized.
- `headlineMediumEmphasized`: Headline, medium, emphasized.
- `headlineSmallEmphasized`: Headline, small, emphasized.
- `titleLargeEmphasized`: Title, large, emphasized.
- `titleMediumEmphasized`: Title, medium, emphasized.
- `titleSmallEmphasized`: Title, small, emphasized.
- `bodyLargeEmphasized`: Body, large, emphasized.
- `bodyMediumEmphasized`: Body, medium, emphasized.
- `bodySmallEmphasized`: Body, small, emphasized.
- `labelLargeEmphasized`: Label, large, emphasized.
- `labelMediumEmphasized`: Label, medium, emphasized.
- `labelSmallEmphasized`: Label, small, emphasized.

## `ExpressiveColorScheme`: `theme.colors.primary`

- `primary`: The accent: the most prominent actions and active states.
- `onPrimary`: Text and icons on `primary`.
- `primaryContainer`: A prominent container in the accent family: the floating action button.
- `onPrimaryContainer`: Text and icons on `primaryContainer`.
- `inversePrimary`: The accent on `inverseSurface`: a snackbar's action.
- `secondary`: A less prominent accent.
- `onSecondary`: Text and icons on `secondary`.
- `secondaryContainer`: A tonal container: the selected navigation item's indicator, tonal buttons.
- `onSecondaryContainer`: Text and icons on `secondaryContainer`.
- `tertiary`: A contrasting accent that balances `primary` and `secondary`.
- `onTertiary`: Text and icons on `tertiary`.
- `tertiaryContainer`: A container in the contrasting accent family.
- `onTertiaryContainer`: Text and icons on `tertiaryContainer`.
- `background`: The page's background; the same as `surface` in Material 3.
- `onBackground`: Text and icons on `background`.
- `surface`: The background every page stands on.
- `onSurface`: Text and icons on `surface` and its containers.
- `surfaceVariant`: A variant background; the same tone as `surfaceContainerHighest`.
- `onSurfaceVariant`: Secondary text and icons on `surface`: idle navigation items, the drag handle.
- `surfaceTint`: The tint Material 3's tonal elevation mixes into `surface`; the same as `primary`.
- `inverseSurface`: A surface that contrasts with `surface`: snackbars.
- `inverseOnSurface`: Text and icons on `inverseSurface`.
- `error`: Errors: the most prominent error state.
- `onError`: Text and icons on `error`.
- `errorContainer`: A container for errors.
- `onErrorContainer`: Text and icons on `errorContainer`.
- `outline`: Important boundaries: a text field's outline.
- `outlineVariant`: Decorative outlines and dividers.
- `scrim`: What a modal surface dims the page with, at the scrim's opacity.
- `surfaceBright`: The brightest surface, in light and dark alike.
- `surfaceContainer`: The default container: the navigation bar.
- `surfaceContainerHigh`: A container a step above `surfaceContainer`.
- `surfaceContainerHighest`: The most prominent surface container.
- `surfaceContainerLow`: A quiet container a step above `surface`: sheets.
- `surfaceContainerLowest`: The quietest container, below `surfaceContainerLow`.
- `surfaceDim`: The dimmest surface, in light and dark alike.
- `primaryFixed`: The accent container that keeps its tone in light and dark.
- `primaryFixedDim`: A stronger `primaryFixed`.
- `onPrimaryFixed`: Text and icons on `primaryFixed` and `primaryFixedDim`.
- `onPrimaryFixedVariant`: Lower-emphasis text and icons on `primaryFixed` and `primaryFixedDim`.
- `secondaryFixed`: The secondary container that keeps its tone in light and dark.
- `secondaryFixedDim`: A stronger `secondaryFixed`.
- `onSecondaryFixed`: Text and icons on `secondaryFixed` and `secondaryFixedDim`.
- `onSecondaryFixedVariant`: Lower-emphasis text and icons on `secondaryFixed` and `secondaryFixedDim`.
- `tertiaryFixed`: The tertiary container that keeps its tone in light and dark.
- `tertiaryFixedDim`: A stronger `tertiaryFixed`.
- `onTertiaryFixed`: Text and icons on `tertiaryFixed` and `tertiaryFixedDim`.
- `onTertiaryFixedVariant`: Lower-emphasis text and icons on `tertiaryFixed` and `tertiaryFixedDim`.
- `shadow`: Elevation's shadow (md.sys.color.shadow): the neutral palette's tone 0 in every theme, which is what Compose's shadows paint with.

## `ExpressiveSpacing`: `ExpressiveSpacing.s16`

- `s0`: 0dp (`md.sys.measurement.space0`).
- `s2`: 2dp (`md.sys.measurement.space25`).
- `s4`: 4dp (`md.sys.measurement.space50`).
- `s6`: 6dp (`md.sys.measurement.space75`).
- `s8`: 8dp (`md.sys.measurement.space100`).
- `s10`: 10dp (`md.sys.measurement.space125`).
- `s12`: 12dp (`md.sys.measurement.space150`).
- `s14`: 14dp (`md.sys.measurement.space175`).
- `s16`: 16dp (`md.sys.measurement.space200`).
- `s20`: 20dp (`md.sys.measurement.space250`).
- `s24`: 24dp (`md.sys.measurement.space300`).
- `s32`: 32dp (`md.sys.measurement.space400`).
- `s36`: 36dp (`md.sys.measurement.space450`).
- `s40`: 40dp (`md.sys.measurement.space500`).
- `s48`: 48dp (`md.sys.measurement.space600`).
- `s56`: 56dp (`md.sys.measurement.space700`).
- `s64`: 64dp (`md.sys.measurement.space800`).
- `s72`: 72dp (`md.sys.measurement.space900`).
- `scale`: Every step, smallest first.

## `ExpressiveTone`: `ExpressiveTone.success`

- `neutral`: A status at rest, a kind, a note: `onSurfaceVariant` text; a tag is outlined in `outlineVariant` (Material's outlined chip), a banner or a state on `surfaceContainerHighest`.
- `primary`: The palette's own: what is chosen, new or in hand (news, a tip, a book being read).
- `error`: The error container: something failed, is overdue or needs fixing.
- `success`: The success container (`ExpressiveThemeData.status`): something passed or went well.
- `warning`: The warning container (`ExpressiveThemeData.status`): something is due soon or needs a look before it fails.

## `ExpressiveSymbols`: `ExpressiveIcon(ExpressiveSymbols.add)`

`accessibilityNew`, `accountBalance`, `accountBalanceWallet`, `accountCircle`, `add`, `addAPhoto`, `addCircle`, `addShoppingCart`, `air`, `alarm`, `analytics`, `apps`, `archive`, `arrowBack`, `arrowDownward`, `arrowDropDown`, `arrowDropUp`, `arrowForward`, `arrowOutward`, `arrowUpward`, `article`, `attachFile`, `attachMoney`, `autoAwesomeMotion`, `autorenew`, `avgPace`, `badge`, `bakeryDining`, `barChart`, `barcodeScanner`, `batteryFull`, `bed`, `bedtime`, `block`, `bloodPressure`, `bodyFat`, `bolt`, `book`, `bookmark`, `bookmarkBorder`, `bugReport`, `build`, `cake`, `calendarMonth`, `calendarToday`, `call`, `camera`, `cameraAlt`, `campaign`, `cancel`, `cardiology`, `changeHistory`, `chat`, `chatBubble`, `check`, `checkBox`, `checkBoxOutlineBlank`, `checkCircle`, `checklist`, `chevronLeft`, `chevronRight`, `circle`, `clearDay`, `clearNight`, `close`, `cloud`, `cloudDownload`, `cloudUpload`, `code`, `comment`, `compress`, `contactMail`, `contacts`, `contentCopy`, `creditCard`, `cycle`, `darkMode`, `dashboard`, `delete`, `description`, `devices`, `dewPoint`, `directionsBike`, `directionsCar`, `directionsRun`, `directionsWalk`, `distance`, `doNotDisturb`, `done`, `download`, `downloadDone`, `draft`, `dragHandle`, `dragIndicator`, `ecg`, `ecgHeart`, `eco`, `edit`, `egg`, `email`, `emojiEmotions`, `emojiEvents`, `error`, `event`, `eventAvailable`, `exercise`, `expandLess`, `expandMore`, `explore`, `extension`, `face`, `favorite`, `favoriteBorder`, `filterList`, `fingerprint`, `firstPage`, `fitnessCenter`, `flag`, `flight`, `foggy`, `folder`, `folderOpen`, `formatBold`, `formatItalic`, `formatListBulleted`, `formatQuote`, `forum`, `forward30`, `fullscreen`, `fullscreenExit`, `graphicEq`, `gridView`, `group`, `groupAdd`, `headphones`, `heartCheck`, `help`, `hiking`, `history`, `home`, `hotel`, `humidityPercentage`, `image`, `inbox`, `indeterminateCheckBox`, `info`, `insights`, `inventory2`, `key`, `keyboard`, `keyboardArrowDown`, `keyboardArrowLeft`, `keyboardArrowRight`, `keyboardArrowUp`, `label`, `language`, `laptop`, `lastPage`, `leaderboard`, `libraryMusic`, `lightMode`, `link`, `list`, `localCafe`, `localDining`, `localDrink`, `localFireDepartment`, `localOffer`, `localShipping`, `locationOn`, `lock`, `lockOpen`, `login`, `logout`, `loyalty`, `map`, `medicalInformation`, `medication`, `menstrualHealth`, `menu`, `menuOpen`, `mic`, `micOff`, `monitorHeart`, `monitorWeight`, `monitoring`, `mood`, `moreHoriz`, `moreVert`, `movie`, `musicNote`, `myLocation`, `navigation`, `nearMe`, `nightlight`, `north`, `notifications`, `notificationsOff`, `nutrition`, `openInFull`, `openInNew`, `palette`, `partlyCloudyDay`, `partlyCloudyNight`, `pause`, `payments`, `pedalBike`, `pending`, `person`, `personAdd`, `pets`, `phone`, `phoneIphone`, `photoCamera`, `photoLibrary`, `pieChart`, `place`, `playArrow`, `playlistAdd`, `podcasts`, `pointOfSale`, `pool`, `print`, `public`, `pulmonology`, `pushPin`, `qrCode`, `qrCodeScanner`, `queueMusic`, `radar`, `radioButtonChecked`, `radioButtonUnchecked`, `rainy`, `readinessScore`, `receipt`, `receiptLong`, `redeem`, `redo`, `refresh`, `remove`, `replay10`, `reply`, `restaurant`, `rowing`, `savings`, `schedule`, `school`, `search`, `selfImprovement`, `sell`, `send`, `settings`, `share`, `shield`, `shoppingBag`, `shoppingCart`, `shuffle`, `skipNext`, `skipPrevious`, `sleepScore`, `sort`, `spa`, `speed`, `spo2`, `sportsEsports`, `sportsGymnastics`, `sprint`, `square`, `stairs`, `star`, `starHalf`, `steps`, `stop`, `store`, `storefront`, `straighten`, `sync`, `taskAlt`, `thermometer`, `thermostat`, `thumbDown`, `thumbUp`, `thunderstorm`, `timer`, `today`, `translate`, `trendingDown`, `trendingFlat`, `trendingUp`, `tune`, `umbrella`, `undo`, `unfoldLess`, `unfoldMore`, `upload`, `verified`, `videocam`, `visibility`, `visibilityOff`, `vitalSigns`, `volumeOff`, `volumeUp`, `wallet`, `warning`, `watch`, `waterDrop`, `waterFull`, `wbSunny`, `wbTwilight`, `weatherSnowy`, `wifi`, `wifiOff`, `work`, `zoomIn`, `zoomOut`
