# Colours, text styles, distances, icons

`theme` is `SpectrumTheme.of(context)`.

## `SpectrumTextTheme`: `theme.textTheme.body.m`

- `typeface`: The face the words are set in.
- `codeTypeface`: The face code is set in.
- `scale`: Whose sizes these are, a pointer's or a finger's.
- `ui`: The words of controls: 14, or 17 for a finger.
- `body`: Text that is read, with more room between its lines.
- `title`: The names of things: a card, a dialog.
- `heading`: The names of pages and of their sections.
- `detail`: Small quiet words.
- `code`: Code.

## `SpectrumColors`: `theme.colors.subdued`

- `brightness`: Whether this is the light or the dark look.
- `palette`: Grey and the eighteen hues, in steps.
- `accent`: The accent: a page's main action, links, what is in progress.
- `informative`: What informs.
- `positive`: What went well.
- `notice`: What needs a look.
- `negative`: What is wrong or destroys something.
- `base`: The page, and the content on a frame.
- `layer1`: The frame round the content, and a quiet card on `base`.
- `layer2`: What stands over the page: a card on a frame, a menu, a dialog.
- `pasteboard`: The ground of an editor, behind what is worked on.
- `heading`: Headings and titles.
- `body`: Words and icons.
- `subdued`: Second lines, a field's name, help under it.
- `detail`: The smallest words.
- `neutral`: What fills a badge or a box that says nothing in particular.
- `disabled`: Words of what is off.
- `disabledFill`: The fill of what is off.
- `line`: Lines between things and round a field.
- `focus`: The ring of keyboard focus.
- `scrim`: What lies over the page under a dialog.
- `isDark`: Whether this is the dark look.
- `gray`: Grey in its steps.
- `strong`: These colours for someone who asks for more contrast: quiet words, lines and fills are stronger.

## `SpectrumTone`: `SpectrumTone.positive`

- `neutral`: Nothing in particular; grey.
- `informative`: Something to know; blue.
- `positive`: It went well, or is on; green.
- `notice`: It needs a look; orange.
- `negative`: It went wrong, or cannot be undone; red.

## `SpectrumHue`: `SpectrumHue.indigo`

- `blue`: Blue, the accent when a theme names none.
- `brown`: Brown.
- `celery`: Celery.
- `chartreuse`: Chartreuse.
- `cinnamon`: Cinnamon.
- `cyan`: Cyan.
- `fuchsia`: Fuchsia.
- `green`: Green.
- `indigo`: Indigo.
- `magenta`: Magenta.
- `orange`: Orange.
- `pink`: Pink.
- `purple`: Purple.
- `red`: Red.
- `seafoam`: Seafoam.
- `silver`: Silver.
- `turquoise`: Turquoise.
- `yellow`: Yellow.

## `SpectrumIcons`: `SpectrumIcon(SpectrumIcons.add)`

`threeD`, `threeDAsset`, `threeDMaterial`, `abc`, `accessibility`, `add`, `addCircle`, `addContent`, `alertDiamond`, `alertTriangle`, `alignBottom`, `alignCenter`, `alignLeft`, `alignMiddle`, `alignRight`, `alignTop`, `animation`, `animationNo`, `app`, `apps`, `appsAll`, `archive`, `arrowCurved`, `arrowHeadTool`, `arrowUpSend`, `artboard`, `aspectRatio`, `asset`, `attach`, `audioWave`, `autoSelectSubject`, `background`, `bell`, `bellRotated`, `binoculars`, `blur`, `bookmark`, `bookmarkSingleFilled`, `briefcase`, `brightnessContrast`, `brush`, `bug`, `building`, `buildings`, `calendar`, `calendarAdd`, `calendarDay`, `calendarEdit`, `calendarWeek`, `callCenter`, `camera`, `cameraProperties`, `cancel`, `channel`, `chartBarVert`, `chartPie`, `chartTrend`, `chat`, `checkBox`, `checkmark`, `checkmarkCircle`, `chevronDoubleLeft`, `chevronDoubleRight`, `chevronDown`, `chevronLeft`, `chevronRight`, `chevronUp`, `circle`, `clock`, `clockPending`, `close`, `closeCaptions`, `closeCircle`, `cloud`, `cloudStateDisconnected`, `cloudStateError`, `cloudStateInProgress`, `cloudStateOnline`, `cloudStatePaused`, `cloudStatePending`, `cloudStateSlowConnection`, `code`, `collection`, `color`, `colorFill`, `comment`, `commentCheckmark`, `commentHide`, `commentRemove`, `commentShow`, `commentText`, `community`, `compare`, `contrast`, `copy`, `cornerRadius`, `cornerRadiusEach`, `crop`, `cropRotate`, `cursorClick`, `cut`, `data`, `dataAdd`, `dataRefresh`, `dataSettings`, `dataUpload`, `delete`, `deviceAll`, `deviceDesktop`, `deviceDesktopMobile`, `deviceLaptop`, `deviceMobile`, `deviceMultiscreen`, `devicePhone`, `deviceTablet`, `directSelect`, `discover`, `distributeBottomEdge`, `distributeHorizontalCenter`, `distributeLeftEdge`, `distributeRightEdge`, `distributeSpaceHorizontally`, `distributeSpaceVertically`, `distributeTopEdge`, `distributeVerticalCenter`, `download`, `draw`, `duplicate`, `edit`, `editNo`, `education`, `effects`, `email`, `emoji`, `erase`, `export`, `exportTo`, `exposure`, `eyedropper`, `feedback`, `file`, `fileAdd`, `fileConvert`, `files`, `fileText`, `fileUser`, `filmstrip`, `filter`, `filters`, `findAndReplace`, `flag`, `folder`, `folderAdd`, `folderBreadcrumb`, `folderClock`, `folderMoveTo`, `folderOpen`, `folderSearch`, `fontPicker`, `fullScreen`, `fullScreenExit`, `gift`, `globeGrid`, `gridTypeDots`, `gridTypeLines`, `group`, `groupNo`, `hand`, `heart`, `heartFilled`, `helpCircle`, `history`, `home`, `image`, `imageAdd`, `images`, `import`, `infoCircle`, `interaction`, `invert`, `invite`, `key`, `keyboard`, `lassoSelect`, `layers`, `layout`, `leave`, `lightbulb`, `lighten`, `line`, `lineHeight`, `link`, `linkVertical`, `listBulleted`, `listMultiSelect`, `listNumbered`, `location`, `lock`, `lockOpen`, `magicWand`, `maximize`, `mediaOffline`, `mention`, `menuHamburger`, `microphone`, `microphoneOff`, `minimize`, `more`, `moreVertical`, `move`, `movieCamera`, `musicNote`, `namingOrder`, `newItem`, `nudge`, `openIn`, `order`, `orientationLandscape`, `orientationPortrait`, `paste`, `path`, `pattern`, `pause`, `pauseCircle`, `penBrush`, `people`, `peopleGroup`, `percentage`, `pinOff`, `pinOn`, `play`, `plugin`, `pluginGear`, `polygon3`, `polygon4`, `polygon5`, `polygon6`, `preview`, `print`, `project`, `projectAddInto`, `projectCreate`, `promote`, `prompt`, `properties`, `publish`, `publishNo`, `radioButton`, `rectangleHoriz`, `redo`, `refresh`, `removeCircle`, `rename`, `replace`, `reportAbuse`, `resize`, `revert`, `reviewLink`, `ribbon`, `rocketQuickActions`, `rotateCounterclockwise`, `rotateClockwise`, `rotateOrientation`, `ruler`, `saveFloppy`, `search`, `select`, `selectAllItems`, `selectAndMove`, `selectMulti`, `selectNo`, `selectNone`, `selectRectangle`, `send`, `settings`, `shapes`, `share`, `shareAndroid`, `shoppingCart`, `shuffle`, `similar`, `slideshow`, `slowConnectionCircle`, `sort`, `sortDown`, `sortUp`, `speedFast`, `stampClone`, `star`, `starFilled`, `stepBackward`, `stepForward`, `stickyNote`, `stopProcessing`, `strokeDotted`, `strokeSolid`, `strokeWidth`, `switchHorizontal`, `switchVertical`, `table`, `tag`, `target`, `temperature`, `template`, `text`, `textAdd`, `textAlignCenter`, `textAlignJustify`, `textAlignJustifyLastCenter`, `textAlignJustifyLastLeft`, `textAlignJustifyLastRight`, `textAlignLeft`, `textAlignRight`, `textBold`, `textCapsAll`, `textCapsSmall`, `textHighlight`, `textIncrease`, `textItalic`, `textNumbers`, `textParagraph`, `textReplaceComment`, `textSize`, `textStrikeThrough`, `textSubscript`, `textSuperscript`, `textUnderline`, `textVariableFontSettings`, `thumbDown`, `thumbUp`, `tools`, `touchOneFingerSwipeLeftRight`, `transcript`, `transformDistort`, `transformGeneric`, `transformPerspective`, `transformSkew`, `transformWarp`, `translate`, `tutorials`, `undo`, `unLink`, `unlinkHoriz`, `unlinkVertical`, `upload`, `uploadToCloud`, `user`, `userAdd`, `userAvatar`, `userAvatarCursor`, `userEdit`, `userFollowing`, `userGroup`, `userLock`, `userSettings`, `usersLock`, `vectorDraw`, `video`, `viewGrid`, `viewGridFluid`, `viewList`, `visibility`, `visibilityOff`, `volumeOff`, `volumeOne`, `volumeTwo`, `wallet`, `webNavBar`, `webPage`, `zoomFitToHeight`, `zoomFitToScreen`, `zoomFitToWidth`, `zoomIn`, `zoomOut`
