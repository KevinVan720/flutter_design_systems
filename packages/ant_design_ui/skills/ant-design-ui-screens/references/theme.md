# Colours, text styles, distances, icons

`theme` is `AntTheme.of(context)`.

## `AntColors`: `theme.colors.textTertiary`

- `brightness`: Light or dark.
- `isStrong`: Whether they are the stronger ones for someone who asks for more contrast.
- `primary`: The app's main colour: the main button, what is chosen.
- `success`: What went well.
- `warning`: What needs care.
- `error`: What went wrong, and what destroys something.
- `info`: What is worth knowing.
- `link`: A link.
- `text`: Words.
- `textSecondary`: Words of less weight.
- `textTertiary`: Notes, and the icons in a field.
- `textQuaternary`: Words in an empty field, and what is turned off.
- `onSolid`: Words on a filled piece.
- `fill`: The strongest grey ground: one that is pressed.
- `fillSecondary`: A grey ground under a pointer, a track.
- `fillTertiary`: A grey ground at rest.
- `fillQuaternary`: The faintest grey ground.
- `solid`: A piece filled with black, or with white on a dark page.
- `solidHover`: It under a pointer.
- `solidActive`: It under a press.
- `onNeutral`: Words on a `solid` piece.
- `layout`: The page.
- `container`: Cards, fields and buttons on the page.
- `elevated`: Menus, dialogs and what else stands over the page.
- `spotlight`: A tooltip.
- `border`: The line round a field or a button.
- `borderSecondary`: The line round a card, or between two parts of one.
- `split`: A line between two things on any ground.
- `mask`: What lies over the page under a dialog.
- `sider`: The ground of a dark side menu, the same in both looks.
- `isDark`: Whether this is the dark look.
- `strong`: These colours for someone who asks for more contrast: quiet words, lines and filled pieces are stronger.

## `AntTone`: `theme.colors.primary.base`

- `base`: The colour itself.
- `hover`: It under a pointer.
- `active`: It under a press.
- `bg`: A pale ground, for a chosen row or a message.
- `bgHover`: That ground under a pointer.
- `bgActive`: That ground under a press.
- `border`: The line round a pale ground, and the ring of keyboard focus.
- `borderHover`: That line under a pointer.
- `outline`: The clear glow round a field that is typed in.

## `AntTextTheme`: `theme.textTheme.heading4`

- `typeface`: The face the words are set in.
- `codeTypeface`: The face code is set in.
- `small`: Small words: 12, compact 10, on a phone 13.
- `base`: Words: 14, compact 12, on a phone 15.
- `large`: Large words, and the rows of a phone's list: 16, compact 14, on a phone 17.
- `heading1`: The largest heading: 38.
- `heading2`: 30.
- `heading3`: 24.
- `heading4`: 20.
- `heading5`: The smallest heading: 16.
- `code`: Code.

## `AntMetrics`: `theme.metrics.lg`

- `controlHeight`: How high a control is.
- `controlHeightSmall`: How high a small one is.
- `controlHeightLarge`: How high a large one is.
- `edge`: The room between a button's edge and its words: 16, compact 12.
- `xxs`: The least room: 4.
- `xs`: Between an icon and its words: 8, compact 4.
- `sm`: 12, compact 8.
- `base`: The usual room: 16, compact 8.
- `md`: 20, compact 16.
- `lg`: The room inside a card: 24, compact 16.
- `xl`: 32.
- `xxl`: 48.

## `AntHue`: `AntHue.purple`

- `red`: Dust red.
- `volcano`: Volcano.
- `orange`: Sunset orange.
- `gold`: Calendula gold.
- `yellow`: Sunrise yellow.
- `lime`: Lime.
- `green`: Polar green.
- `cyan`: Cyan.
- `blue`: Daybreak blue, the usual main colour.
- `geekblue`: Geek blue.
- `purple`: Golden purple.
- `magenta`: Magenta.

## `AntStatus`: `AntStatus.success`

- `neutral`: Nothing to say; grey.
- `processing`: It goes on; blue.
- `success`: It worked; green.
- `warning`: It needs care; orange.
- `error`: It went wrong; red.

## `AntIcons`: `AntIcon(AntIcons.plusOutlined)`

`accountBookOutlined`, `accountBookFilled`, `aimOutlined`, `alertOutlined`, `alertFilled`, `alignCenterOutlined`, `alignLeftOutlined`, `alignRightOutlined`, `anthropicFilled`, `apartmentOutlined`, `apiOutlined`, `apiFilled`, `appstoreOutlined`, `appstoreFilled`, `appstoreAddOutlined`, `areaChartOutlined`, `arrowDownOutlined`, `arrowLeftOutlined`, `arrowRightOutlined`, `arrowUpOutlined`, `arrowsAltOutlined`, `audioOutlined`, `audioFilled`, `audioMutedOutlined`, `auditOutlined`, `backwardOutlined`, `backwardFilled`, `bankOutlined`, `bankFilled`, `barChartOutlined`, `barcodeOutlined`, `barsOutlined`, `bellOutlined`, `bellFilled`, `bgColorsOutlined`, `blockOutlined`, `boldOutlined`, `bookOutlined`, `bookFilled`, `borderOutlined`, `borderBottomOutlined`, `borderHorizontalOutlined`, `borderInnerOutlined`, `borderLeftOutlined`, `borderOuterOutlined`, `borderRightOutlined`, `borderTopOutlined`, `borderVerticleOutlined`, `borderlessTableOutlined`, `boxPlotOutlined`, `boxPlotFilled`, `branchesOutlined`, `bugOutlined`, `bugFilled`, `buildOutlined`, `buildFilled`, `bulbOutlined`, `bulbFilled`, `calculatorOutlined`, `calculatorFilled`, `calendarOutlined`, `calendarFilled`, `cameraOutlined`, `cameraFilled`, `carOutlined`, `carFilled`, `caretDownOutlined`, `caretDownFilled`, `caretLeftOutlined`, `caretLeftFilled`, `caretRightOutlined`, `caretRightFilled`, `caretUpOutlined`, `caretUpFilled`, `carryOutOutlined`, `carryOutFilled`, `checkOutlined`, `checkCircleOutlined`, `checkCircleFilled`, `checkSquareOutlined`, `checkSquareFilled`, `ciOutlined`, `ciCircleOutlined`, `ciCircleFilled`, `claudeFilled`, `clearOutlined`, `clockCircleOutlined`, `clockCircleFilled`, `closeOutlined`, `closeCircleOutlined`, `closeCircleFilled`, `closeSquareOutlined`, `closeSquareFilled`, `cloudOutlined`, `cloudFilled`, `cloudDownloadOutlined`, `cloudServerOutlined`, `cloudSyncOutlined`, `cloudUploadOutlined`, `clusterOutlined`, `codeOutlined`, `codeFilled`, `coffeeOutlined`, `columnHeightOutlined`, `columnWidthOutlined`, `commentOutlined`, `compassOutlined`, `compassFilled`, `compressOutlined`, `consoleSqlOutlined`, `contactsOutlined`, `contactsFilled`, `containerOutlined`, `containerFilled`, `controlOutlined`, `controlFilled`, `copyOutlined`, `copyFilled`, `copyrightOutlined`, `copyrightCircleOutlined`, `copyrightCircleFilled`, `creditCardOutlined`, `creditCardFilled`, `crownOutlined`, `crownFilled`, `customerServiceOutlined`, `customerServiceFilled`, `dashOutlined`, `dashboardOutlined`, `dashboardFilled`, `databaseOutlined`, `databaseFilled`, `deepSeekFilled`, `deleteOutlined`, `deleteFilled`, `deleteColumnOutlined`, `deleteRowOutlined`, `deliveredProcedureOutlined`, `deploymentUnitOutlined`, `desktopOutlined`, `diffOutlined`, `diffFilled`, `disconnectOutlined`, `dislikeOutlined`, `dislikeFilled`, `dollarOutlined`, `dollarCircleOutlined`, `dollarCircleFilled`, `dotChartOutlined`, `doubleLeftOutlined`, `doubleRightOutlined`, `downOutlined`, `downCircleOutlined`, `downCircleFilled`, `downSquareOutlined`, `downSquareFilled`, `downloadOutlined`, `dragOutlined`, `editOutlined`, `editFilled`, `elevenLabsFilled`, `ellipsisOutlined`, `enterOutlined`, `environmentOutlined`, `environmentFilled`, `euroOutlined`, `euroCircleOutlined`, `euroCircleFilled`, `exceptionOutlined`, `exclamationOutlined`, `exclamationCircleOutlined`, `exclamationCircleFilled`, `expandOutlined`, `expandAltOutlined`, `experimentOutlined`, `experimentFilled`, `exportOutlined`, `eyeOutlined`, `eyeFilled`, `eyeInvisibleOutlined`, `eyeInvisibleFilled`, `fallOutlined`, `fastBackwardOutlined`, `fastBackwardFilled`, `fastForwardOutlined`, `fastForwardFilled`, `fieldBinaryOutlined`, `fieldNumberOutlined`, `fieldStringOutlined`, `fieldTimeOutlined`, `fileOutlined`, `fileFilled`, `fileAddOutlined`, `fileAddFilled`, `fileDoneOutlined`, `fileExcelOutlined`, `fileExcelFilled`, `fileExclamationOutlined`, `fileExclamationFilled`, `fileGifOutlined`, `fileImageOutlined`, `fileImageFilled`, `fileJpgOutlined`, `fileMarkdownOutlined`, `fileMarkdownFilled`, `filePdfOutlined`, `filePdfFilled`, `filePptOutlined`, `filePptFilled`, `fileProtectOutlined`, `fileSearchOutlined`, `fileSyncOutlined`, `fileTextOutlined`, `fileTextFilled`, `fileUnknownOutlined`, `fileUnknownFilled`, `fileWordOutlined`, `fileWordFilled`, `fileZipOutlined`, `fileZipFilled`, `filterOutlined`, `filterFilled`, `fireOutlined`, `fireFilled`, `flagOutlined`, `flagFilled`, `folderOutlined`, `folderFilled`, `folderAddOutlined`, `folderAddFilled`, `folderOpenOutlined`, `folderOpenFilled`, `folderViewOutlined`, `fontColorsOutlined`, `fontSizeOutlined`, `forkOutlined`, `formOutlined`, `formatPainterOutlined`, `formatPainterFilled`, `forwardOutlined`, `forwardFilled`, `frownOutlined`, `frownFilled`, `fullscreenOutlined`, `fullscreenExitOutlined`, `functionOutlined`, `fundOutlined`, `fundFilled`, `fundProjectionScreenOutlined`, `fundViewOutlined`, `funnelPlotOutlined`, `funnelPlotFilled`, `gatewayOutlined`, `geminiFilled`, `gifOutlined`, `giftOutlined`, `giftFilled`, `globalOutlined`, `goldOutlined`, `goldFilled`, `goldenFilled`, `groupOutlined`, `hddOutlined`, `hddFilled`, `heartOutlined`, `heartFilled`, `heatMapOutlined`, `highlightOutlined`, `highlightFilled`, `historyOutlined`, `holderOutlined`, `homeOutlined`, `homeFilled`, `hourglassOutlined`, `hourglassFilled`, `huggingFaceFilled`, `idcardOutlined`, `idcardFilled`, `importOutlined`, `inboxOutlined`, `infoOutlined`, `infoCircleOutlined`, `infoCircleFilled`, `insertRowAboveOutlined`, `insertRowBelowOutlined`, `insertRowLeftOutlined`, `insertRowRightOutlined`, `insuranceOutlined`, `insuranceFilled`, `interactionOutlined`, `interactionFilled`, `issuesCloseOutlined`, `italicOutlined`, `keyOutlined`, `laptopOutlined`, `layoutOutlined`, `layoutFilled`, `leftOutlined`, `leftCircleOutlined`, `leftCircleFilled`, `leftSquareOutlined`, `leftSquareFilled`, `likeOutlined`, `likeFilled`, `lineOutlined`, `lineChartOutlined`, `lineHeightOutlined`, `linkOutlined`, `loadingOutlined`, `loading3QuartersOutlined`, `lockOutlined`, `lockFilled`, `loginOutlined`, `logoutOutlined`, `macCommandOutlined`, `macCommandFilled`, `mailOutlined`, `mailFilled`, `manOutlined`, `mastodonFilled`, `medicineBoxOutlined`, `medicineBoxFilled`, `mehOutlined`, `mehFilled`, `menuOutlined`, `menuFoldOutlined`, `menuUnfoldOutlined`, `mergeOutlined`, `mergeFilled`, `mergeCellsOutlined`, `messageOutlined`, `messageFilled`, `metaFilled`, `minusOutlined`, `minusCircleOutlined`, `minusCircleFilled`, `minusSquareOutlined`, `minusSquareFilled`, `mistralFilled`, `mobileOutlined`, `mobileFilled`, `moneyCollectOutlined`, `moneyCollectFilled`, `monitorOutlined`, `moonOutlined`, `moonFilled`, `moreOutlined`, `mutedOutlined`, `mutedFilled`, `netflixFilled`, `nodeCollapseOutlined`, `nodeExpandOutlined`, `nodeIndexOutlined`, `notificationOutlined`, `notificationFilled`, `numberOutlined`, `ollamaFilled`, `oneToOneOutlined`, `orderedListOutlined`, `paperClipOutlined`, `partitionOutlined`, `pauseOutlined`, `pauseCircleOutlined`, `pauseCircleFilled`, `payCircleOutlined`, `payCircleFilled`, `percentageOutlined`, `perplexityFilled`, `phoneOutlined`, `phoneFilled`, `picCenterOutlined`, `picLeftOutlined`, `picRightOutlined`, `pictureOutlined`, `pictureFilled`, `pieChartOutlined`, `pieChartFilled`, `playCircleOutlined`, `playCircleFilled`, `playSquareOutlined`, `playSquareFilled`, `plusOutlined`, `plusCircleOutlined`, `plusCircleFilled`, `plusSquareOutlined`, `plusSquareFilled`, `poundOutlined`, `poundCircleOutlined`, `poundCircleFilled`, `poweroffOutlined`, `printerOutlined`, `printerFilled`, `productOutlined`, `productFilled`, `profileOutlined`, `profileFilled`, `projectOutlined`, `projectFilled`, `propertySafetyOutlined`, `propertySafetyFilled`, `pullRequestOutlined`, `pushpinOutlined`, `pushpinFilled`, `qrcodeOutlined`, `questionOutlined`, `questionCircleOutlined`, `questionCircleFilled`, `qwenFilled`, `radarChartOutlined`, `radiusBottomleftOutlined`, `radiusBottomrightOutlined`, `radiusSettingOutlined`, `radiusUpleftOutlined`, `radiusUprightOutlined`, `readOutlined`, `readFilled`, `reconciliationOutlined`, `reconciliationFilled`, `redEnvelopeOutlined`, `redEnvelopeFilled`, `redoOutlined`, `reloadOutlined`, `replicateFilled`, `restOutlined`, `restFilled`, `retweetOutlined`, `rightOutlined`, `rightCircleOutlined`, `rightCircleFilled`, `rightSquareOutlined`, `rightSquareFilled`, `riseOutlined`, `robotOutlined`, `robotFilled`, `rocketOutlined`, `rocketFilled`, `rollbackOutlined`, `rotateLeftOutlined`, `rotateRightOutlined`, `safetyOutlined`, `safetyCertificateOutlined`, `safetyCertificateFilled`, `saveOutlined`, `saveFilled`, `scanOutlined`, `scheduleOutlined`, `scheduleFilled`, `scissorOutlined`, `searchOutlined`, `securityScanOutlined`, `securityScanFilled`, `selectOutlined`, `sendOutlined`, `settingOutlined`, `settingFilled`, `shakeOutlined`, `shareAltOutlined`, `shopOutlined`, `shopFilled`, `shoppingOutlined`, `shoppingFilled`, `shoppingCartOutlined`, `shrinkOutlined`, `signalFilled`, `signatureOutlined`, `signatureFilled`, `sisternodeOutlined`, `skinOutlined`, `skinFilled`, `slidersOutlined`, `slidersFilled`, `smallDashOutlined`, `smileOutlined`, `smileFilled`, `snapchatFilled`, `snippetsOutlined`, `snippetsFilled`, `solutionOutlined`, `sortAscendingOutlined`, `sortDescendingOutlined`, `soundOutlined`, `soundFilled`, `splitCellsOutlined`, `starOutlined`, `starFilled`, `stepBackwardOutlined`, `stepBackwardFilled`, `stepForwardOutlined`, `stepForwardFilled`, `stockOutlined`, `stopOutlined`, `stopFilled`, `strikethroughOutlined`, `subnodeOutlined`, `sunOutlined`, `sunFilled`, `swapOutlined`, `swapLeftOutlined`, `swapRightOutlined`, `switcherOutlined`, `switcherFilled`, `syncOutlined`, `tableOutlined`, `tabletOutlined`, `tabletFilled`, `tagOutlined`, `tagFilled`, `tagsOutlined`, `tagsFilled`, `teamOutlined`, `telegramFilled`, `threadsFilled`, `thunderboltOutlined`, `thunderboltFilled`, `toTopOutlined`, `toolOutlined`, `toolFilled`, `trademarkOutlined`, `trademarkCircleOutlined`, `trademarkCircleFilled`, `transactionOutlined`, `translationOutlined`, `trophyOutlined`, `trophyFilled`, `truckOutlined`, `truckFilled`, `underlineOutlined`, `undoOutlined`, `ungroupOutlined`, `unlockOutlined`, `unlockFilled`, `unorderedListOutlined`, `upOutlined`, `upCircleOutlined`, `upCircleFilled`, `upSquareOutlined`, `upSquareFilled`, `uploadOutlined`, `usbOutlined`, `usbFilled`, `userOutlined`, `userAddOutlined`, `userDeleteOutlined`, `userSwitchOutlined`, `usergroupAddOutlined`, `usergroupDeleteOutlined`, `verifiedOutlined`, `verticalAlignBottomOutlined`, `verticalAlignMiddleOutlined`, `verticalAlignTopOutlined`, `verticalLeftOutlined`, `verticalRightOutlined`, `videoCameraOutlined`, `videoCameraFilled`, `videoCameraAddOutlined`, `walletOutlined`, `walletFilled`, `warningOutlined`, `warningFilled`, `wifiOutlined`, `womanOutlined`, `zoomInOutlined`, `zoomOutOutlined`
