# Colours, text styles, distances, icons

`theme` is `SpectrumTheme.of(context)`.

## `SpectrumTextTheme`: `theme.textTheme.body.m`

- `typeface`: The font for text.
- `codeTypeface`: The font for code.
- `scale`: The scale these sizes are for.
- `ui`: The text of controls.
- `body`: Text to read, with more space between its lines.
- `title`: Titles, such as those of cards and dialogs.
- `heading`: Headings of pages and sections.
- `detail`: Small, less important text.
- `code`: Code.

## `SpectrumColors`: `theme.colors.subdued`

- `brightness`: Whether these are for light or dark mode.
- `palette`: All steps of grey and of the 18 hues.
- `accent`: The accent, for main buttons, links and progress.
- `informative`: The colour for information.
- `positive`: The colour for success.
- `notice`: The colour for a warning.
- `negative`: The colour for an error or a destructive action.
- `base`: The background of a page.
- `layer1`: The background of a navigation, a block of code and a secondary card.
- `layer2`: The background of what is above the page, such as a menu or a dialog.
- `pasteboard`: The background of an editor, behind the document.
- `heading`: The colour of headings and titles.
- `body`: The colour of text and icons.
- `subdued`: The colour of less important text, such as a field's label or help text.
- `detail`: The colour of the smallest text.
- `neutral`: The fill of a badge without a meaning of its own.
- `disabled`: The text of a disabled component.
- `disabledFill`: The fill of a disabled component.
- `line`: The colour of lines, and of the border of a field.
- `focus`: The colour of the focus ring.
- `scrim`: The colour over the page behind a dialog.
- `isDark`: Whether these are the colours of dark mode.
- `gray`: The steps of grey.
- `strong`: These colours with more contrast, for a user who asked the device for it.

## `SpectrumTone`: `SpectrumTone.positive`

- `neutral`: No special meaning, in grey.
- `informative`: Something to know, in blue.
- `positive`: Something good or active, in green.
- `notice`: Something that needs attention, in orange.
- `negative`: Something that went wrong or can't be undone, in red.

## `SpectrumHue`: `SpectrumHue.indigo`

- `blue`: Blue, the default accent.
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
