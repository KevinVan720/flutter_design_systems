## 1.2.0

### Added

- `SpectrumStatGroup` round `SpectrumStat`s that stand side by side shows their numbers in one size. Each shrank to fit
  its own tile, so the longer number was the smaller one.
- The skill `spectrum-ui-screens` has a page on painting a widget of your own, a chart or a dial say, that looks like
  the package's.
- The package's own import brings ui_core's `RawMenuEntry`, `RawOtpController`, `RawOverlayAnchor`, `RawSheetEdge` and
  `RawToastController` too, so an app needs no import of ui_core for them.

### Changed

- `SpectrumPromptField` stays in view as it grows with ui_core's `RawWholeInView`, in place of a part of its own. It
  needs ui_core 3.22.0. Nothing looks or acts otherwise.

### Fixed

- The arrows of a `SpectrumBreadcrumbs` stand as far from a short step as from a long one. A step of a few letters had
  the width of a tap target round it, which moved them away. It is as easy to press as before, beside its word too.
- `SpectrumSliverAppBar` without a back button or actions showed its title twice on a phone while the page was at its
  top. The small one now comes when the large one has gone.
- The ring of a picked point in a line or area chart is open: it shows the card or the colour the chart stands on,
  where it was filled with the page's colour.
- A `SpectrumPromptField` is a stop of its own for a screen reader. Words that stood beside it, the name over a talk
  say, were read as part of its name.
- The examples of `SpectrumToolbar`, `SpectrumSwipeActions`, `SpectrumSectionHeader`, `SpectrumTag` and
  `showSpectrumImageViewer` compile. Most named a button this package does not have.
- The light round a focused `SpectrumPromptField` and the shadows of small components cost a phone's browser less: the
  engine blurred each in passes of its own, again in every frame, also while a page only scrolled. They are drawn
  without a blur (`paintSoftShadow` of ui_core 3.22.0) and look the same.
- A `SpectrumTextField` that grows with its lines is as high with one of them as the other fields. It was 4 px higher.
  So is a `SpectrumTagInput` under a finger; it was 2 px higher.
- A `SpectrumActionButton` in a `SpectrumTextField` leaves the field's edge free, 4 px over and under it. It covered the
  edge.
- The space after such a button is the same as above it, 4 px, for a finger and for a mouse, right to left too. It was
  14 to 17. One with a text stands in the middle; it was half a pixel or more too low, and at 200 % text size it filled
  the field.
- At 200 % text size a `SpectrumTagInput` is as high as a `SpectrumTextField`. It was 6 px higher.
- A screen reader hears the `semanticLabel` of a `SpectrumDateRangePicker`.

## 1.1.1

### Fixed

- An open list of a `SpectrumComboBox` marks its rows as Adobe's own does, and as a `SpectrumPicker`: the chosen row is
  filled as the list opens, and the blue ring comes with an arrow key. It stood round the chosen row of every list, beside a
  second row under the pointer. So does the list of a `SpectrumTagInput`, a `SpectrumMentions` and a
  `SpectrumCommandPalette`.
- In an open list or menu one row at most is filled or ringed, the last one the pointer or an arrow key went to. After an
  arrow key the row under a resting pointer stayed filled.
- The arrow of a `SpectrumTooltip` points at its control where the edge of the screen moved the box aside. It stood in the
  middle of the box.
- What is clear is as even with a shadow as without: on a `SpectrumSurface` whose `fill` lets the page through, the shadow
  of its elevation showed inside the box.
- A press in a `SpectrumOtpField` puts the strong edge round the character's box alone, as in a `SpectrumTextField`; the
  blue ring comes with a key.
- In a `SpectrumNavigationBar` the place under the pointer has a paler ground than the open one. Both had the same.
- The line between two steps of a `SpectrumStepProgress` is one line. It was two halves, and in some widths a seam showed
  between them.
- The words of a `SpectrumTextField`, a `SpectrumPicker`, a `SpectrumSearchField` and a `SpectrumComboBox` stand in the
  middle of their field, by their capitals. They stood 0.7 px over it at the usual text size.
- Round a square piece the ring of the focus is square. Its corners were round.
- The arrow of a `SpectrumPagination` that leads past the first or the last page is pale, and so is a whole one without an
  `onChanged`. They looked as if they worked.
- The numbers of a `SpectrumPagination` stand 8 apart, as Adobe's own buttons in a row, so that the ring round one keeps
  off the next. They stood 2 apart, and it lay on the open page. Round a star of a `SpectrumRating` it is closer, and
  keeps off the stars beside it.
- The ring round one of the joined buttons of a `SpectrumActionButtonGroup`, a `SpectrumToggleButtonGroup` or a
  `SpectrumSplitButton` is whole. Its end lay under the next button.
- The ring round a button, a tool, a link or a cross with a `staticColor` has that colour, as Adobe's own, and so has the
  one round the cross of a filled `SpectrumInlineAlert`. It was blue on every ground.
- What a `SpectrumDatePicker` with `showTime` opens is as wide as its month. It was as wide as the window.
- The focus ring round the first card of a `SpectrumBoard`'s column is whole while the column scrolls. Its top was cut.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- A page scrolls with a growing message until the whole `SpectrumPromptField` is in sight. Near a window's foot its send
  button stayed out of sight under the words.

## 1.1.0

### Added

- `SpectrumThemeData.outlinedButtons`: the variants of a `SpectrumButton` and a `SpectrumSplitButton` that have an edge
  alone where a button doesn't say, as the main, the secondary and the negative one had in the first Spectrum. A
  button's own `fillStyle` goes before it; it is null now where none is given.

### Fixed

- A `SpectrumPromptField` takes its corner from `SpectrumCorners.panel`, and the ring round it and its glow follow. Its
  corners were fixed. In the usual theme it looks as before.
- A `SpectrumSplitButton` takes its corners from `SpectrumCorners.button`. It had round ends whatever the theme said.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- The finest shadow round a card, a select box and a toolbar takes a phone less time to draw. It was so slightly blurred
  that Flutter's renderer took the long way for it, anew for every frame. It looks the same.

## 1.0.0

The names stay as they are until 2.0. Some change once more before that, so that a part, a parameter or a style is called
the same in every look.

### Fixed

- In `SpectrumBreadcrumbs` the button of the steps left out works over its whole width. At its outer edge a press did
  nothing.

### Moving from 0.x

Set the constraint to `^1.0.0` and run `dart fix --apply`. It makes these changes:

| 0.x | 1.0 |
| --- | --- |
| `SpectrumPagination.count` | `pageCount` |
| `SpectrumStepProgress.current` | `currentStep` |
| `SpectrumSegment.showsLabel` | `showLabel` |
| `SpectrumPopover.showsArrow` | `showArrow` |
| `SpectrumDatePicker.showsTime` | `showTime` |
| `SpectrumNumberField.showsStepper` | `showStepper` |
| `SpectrumKbd(label: '⌘K')` | `SpectrumKbd('⌘K')` |

These are yours to make; the analyzer names each place:

| 0.x | 1.0 |
| --- | --- |
| `RenderSpectrumSurface`, `SpectrumRunsInSight`, `spectrumPageMargin` | not in the library any more: they had no use outside |

## 0.2.0

### Added

- A skill for coding agents, `spectrum-ui-screens`: which part to use for what, their names and parameters, what makes
  a screen Adobe Spectrum, and a checklist. `dart run skills@ get --skill spectrum-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet are a modal in the middle: Adobe keeps a tray for small
  screens. On a phone they rise from the foot as before. `dialogFrom` on `showSpectrumBottomSheet` and
  `showSpectrumActionSheet` sets the width; null keeps them at the foot of every window.

### Fixed

- A style's `side` and `shadows` are drawn: the width of the line round a button, a field, a card, a menu or a dialog,
  and shadows of your own. Both had no effect. In a theme they leave out quiet buttons and quiet pickers.
- The words of a toast stand in the middle of the sign before them, and on the line of the action beside them. They
  stood 1.5 over it.
- New `colors` in `SpectrumThemeData.copyWith` colour the text too. It kept the old ones: dark words on a dark page. The
  typeface, sizes, weights and colours you had set in the `textTheme` stay.
- `package:spectrum_ui/spectrum_ui.dart` exports ui_core's `RawTapTargetScope`, `RawTapTargets` and `RawTypeface`, which
  the README and the docs tell a page to use. It had to import ui_core for them.

## 0.1.0

The first release of the Adobe Spectrum look: grey frames round white panels, black headings, pills that decide and boxes
that work.

- `SpectrumApp` and `SpectrumThemeData`, light and dark, with Spectrum's colours, its two sizes for pointer and finger,
  and the typefaces Frame Sans and Frame Code.
- `SpectrumApp.router` for a router, `SpectrumScaffold.branches` with a navigator for each place, and `SpectrumHost` for
  an app that stands on another app widget.
- The theme takes your accent, corners, scale and typeface. A `SpectrumStyle` changes one kind of part, or one part.
- The parts of Spectrum 2 on ui_core's behaviours, the prompt field with its light and the charts among them, and the
  parts an app needs beside them, such as a board, mentions and an image viewer. The README lists them; each has a page
  with an example in the docs.
- Every part works by finger, pointer, keyboard and screen reader, from right to left and at 200 % text, and follows
  Reduce Motion and Increase Contrast.
