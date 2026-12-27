## 0.2.0

- `OneSlideToConfirm` and `OneHoldToConfirm`, for a step that should not happen by accident. A blue disc goes into the
  ring at the track's end. `onConfirm` may take its time and may fail: the part shows both.
- `OneMentions` round a text field: people after @, commands after /, each one piece of the text on a pale tint.
- `OneThumbnail` and `showOneImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or pull it
  away to close it. Round buttons and a floating bar stand over it; a tap hides them.
- `OneBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `OneThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `OneTextField`: how the text could go on, fainter than what is typed.
- `OneDataTable.detailBuilder`: rows that open to show more under them.
- `OneMeter.parts`: a meter of several parts, each in its own colour.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.

## 0.1.0

The first release of the One UI look: white groups on pale grey, one blue, and pages that begin in the middle of the screen.

- `OneApp` and `OneThemeData`, light and dark, with Figtree for every word and Geist Mono for code.
- `OneFeel` changes the accent, the corners, the lines between rows, the empty part over a page, the floating bars, a
  slider's thickness, the press and the shadows: for the app, for one kind of part or for one part.
- `OneColors.from` makes a set of colours from one.
- A page's name in an empty upper third that goes as the page scrolls, round buttons that stay, a floating bar with
  the main action beside it, a list at a wide window's side, dialogs that open near what was pressed, pages that follow
  the finger back, and lists that stretch at their ends.
- Every part works by finger, pointer, keyboard and screen reader, from right to left and at 200 % text, and follows
  Reduce Motion and Increase Contrast.
