## 1.3.0

### Added

- `AntStatisticGroup` round `AntStatistic`s that stand side by side shows their numbers in one size. Each shrank to fit
  its own tile, so the longer number was the smaller one.
- The skill `ant-design-ui-screens` has a page on painting a widget of your own, a chart or a dial say, that looks like
  the package's.
- The package's own import brings ui_core's `RawMenuEntry`, `RawOverlayAnchor`, `RawToastController` and `RawTypeface`
  too, so an app needs no import of ui_core for them.

### Fixed

- The slashes of an `AntBreadcrumb` stand as far from a short step as from a long one. A step of a few letters had the
  width of a tap target round it, which moved them away. It is as easy to press as before, beside its word too.
- A button at the end of an `AntInput` takes the field's height. It made the field up to 18 px higher.
- An `AntButton` in an `AntInput` is a small one, 24 high in a field of 32, and leaves the field's edge free.
- The space after an `AntButton` at the end of an `AntInput` is the same as above it, 4 px, for a finger and for a
  mouse, right to left too. It was 12 to 20. On a phone, where the field is as high as the button needs, both are 12; an
  icon's button had 16 after it.
- At 200 % text size an `AntMultiSelect` is as high as an `AntInput`. It was 2 px higher.
- On a phone an `AntInputNumber` is wider where its number needs it. It cut off a number of five digits.
- On a phone the spinner over a picture that `AntUploadPictures` is sending is white. It was grey on its dark layer, and
  with high contrast black, so that nobody saw it.
- With reduced motion the spinner on a phone is two thirds of a circle. It stood still at its shortest, as a small dash.
- In a browser the page stands still for less time when a visit begins and when the first menu opens: the engine
  compiled a program for each kind of soft shadow. The shadow of a card, a menu, a drawer, a dialog or a slider's handle
  is drawn without a blur now (`paintBoxShadow` of ui_core 3.22.0) and looks the same.
- In a browser the first scroll and the first change of page of a visit compile fewer programs: every rounded clip takes
  the same one now, wherever it lies (`RawClipRRect` of ui_core 3.22.0).
- In a browser the gradients of a skeleton, a picker and a heatmap are compiled sooner (`RawGradient` of ui_core
  3.22.0). They look the same.

## 1.2.0

### Added

- `AntCorners.fullMaxRadius`: the most a round end's corner may be, on a round button, a floating button, a badge and the
  keys over a picture. Null, as the makers have it, is half their height. Under 24 the corners with a number of their
  own, a key's cap, the ends of a code's field, shrink alike.
- `AntCorners.copyWith`.

### Fixed

- The rows of an open list have no ring, as Ant Design's own: the row that Enter takes is filled, as the one under the
  pointer is, and it is one row. An `AntAutoComplete`, an `AntMultiSelect` and an `AntMentions` drew a blue ring round it
  and filled a second one under the pointer; an `AntSelect` drew the ring after an arrow key.
- In an `AntDropdown` one row at most is filled or ringed, the last one the pointer or an arrow key went to.
- The arrow of an `AntTooltip` points at its control where the edge of the screen moved the box aside, and in the
  placements at one end of the control. It stood in the middle of the box.
- What is clear is as even with a shadow as without: on an `AntSurface` whose `fill` lets the page through, its shadows
  showed inside the box.
- The calendar's and the clock's button at the end of an `AntDatePicker`, `AntDateRangePicker` and `AntTimePicker` shows its
  own ring alone when Tab reaches it. The field had its blue edge round it as well.
- The pointer lights the edge of the one box of an `AntOtp` that it is on. All of them lit up.
- The first row of an `AntCommandPalette` keeps off the line under the search by as much as the rows keep off the sides.
  It touched the line.
- Under a finger the button of an `AntSearch` stands on the field's line. It hung 4 px lower.
- Round a square piece the ring of the focus, the wave of a press and the band of an open field are square. Their corners were
  round.
- A tooltip's line stands in the middle of its box on a phone. It stood 3 px above it.
- The chosen one of an `AntRadioGroup.buttons` keeps its whole line while another is pressed.
- The icon buttons and short choices of an `AntCompact` and of an `AntRadioGroup.buttons` touch under a finger too. They
  stood 7 px apart, with the square ends of a joined row.
- The focus ring round the first card of a column in an `AntBoard` is whole while the column scrolls. Its top was cut.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.

## 1.1.0

### Changed

- `AntSider.dark` and `AntMenu.dark` may be left out. The side's ground then says whether its words are white: the
  theme's `AntColors.sider`, or the one of its style. A menu in it is as dark as the side and stands on its ground. A
  theme with a light `sider` had white words on it unless every side and every menu said `dark: false`. A menu that
  gave no `dark` in a dark side was a white box in it; give `dark: false` for that one.
- What stands in an `AntSider`'s `header` and `footer` has the colour of the menu's words, unless it has one of its
  own.

### Fixed

- Under an open name of a dark `AntMenu`, and at the foot of an `AntSider` that can be drawn in, the ground is a darker
  and a lighter step of the theme's `sider`. Both were deep blue on a side of any colour.
- An `AntCollapse` on a phone has a style's `side` all round it, with its corners. It showed as two strokes, one over
  it and one under it.
- The button in a phone's message has the colour of the words over it, its line too. It took `AntColors.onSolid`, dark
  on the dark notice where the main button has dark words, and the line of the theme's `buttonStyle`.
- A field with `AntFieldVariant.borderless` has no box whatever the theme's `inputStyle` or `selectStyle` says: no
  line, no ground, no shadow and no room at its edge. A `side` in the theme drew a box round it, on a phone too. The
  words, the icons and the least height still come from the theme.
- A field with `AntFieldVariant.underlined` has the theme's `side` as the line under it and none round it. It had a
  thin line on all four sides, and so had every such field that is off.
- The calendar's button in an `AntDatePicker`, an `AntDateRangePicker` and an `AntTimePicker` no longer takes the
  ground, the line and the shadow of the theme's `inputStyle`; they are the field's alone.
- On a phone a screen reader hears which `AntDropdownItem` is `checked`: its row in the sheet is said to be selected. It
  was only bold.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.

## 1.0.0

The names stay as they are until 2.0. Some change once more before that, so that a part, a parameter or a style is called
the same in every look.

### Added

- `AntLayout.branches`: each place of an app keeps the pages opened in it. One list of places gives the bar at a phone's
  foot and the menu at a computer's side. On a computer an opened page has a way back at its head, unless it has an
  `AntNavBar` or an `AntBreadcrumb`; `showBack` turns it off.

### Fixed

- A collapsed `AntMenu` shows an `AntBadge` given as `extra` on the icon, and a screen reader hears it. It showed only
  in the open menu.
- An `AntTooltip` goes at once as a menu or a dialog opens over its page, also when a screen reader pressed the button.
- The hand no longer shows over an arrow of an `AntCarousel` that leads nowhere and is not there to see.

### Moving from 0.x

Set the constraint to `^1.0.0` and run `dart fix --apply`. It makes these changes:

| 0.x | 1.0 |
| --- | --- |
| `AntPagination.count` | `pageCount` |
| `AntSegment.showsLabel` | `showLabel` |
| `AntKbd(label: '⌘K')` | `AntKbd('⌘K')` |

These are yours to make; the analyzer names each place:

| 0.x | 1.0 |
| --- | --- |
| `antDeep`, `RenderAntSurface` | not in the library any more: they had no use outside |

## 0.2.0

### Added

- A skill for coding agents, `ant-design-ui-screens`: which part to use for what, their names and parameters, what
  makes a screen Ant Design, and a checklist. `dart run skills@ get --skill ant-design-ui-screens` puts it in your
  app.

### Changed

- In a window from 600 wide an action sheet stands in the middle; Ant Design has one on phones only. On a phone it
  rises from the foot as before. `dialogFrom` on `showAntActionSheet` sets the width; null keeps it at the foot of
  every window.

### Fixed

- A style's `side` and `shadows` are drawn: the width of the line round a button, a field, a card, a menu or a dialog,
  and shadows of your own. Both had no effect. In a theme they leave out text and link buttons and the fields without a
  box.
- What fills `AntHoldToConfirm` while it is held stays inside the line round the button. It lay over the line, and the
  red of a delete turned pale.
- `package:ant_design_ui/ant_design_ui.dart` exports ui_core's `RawTapTargetScope` and `RawTapTargets`, which the README
  and the docs tell a page to use. It had to import ui_core for them.
- An `AntDropdown` opens at a control wider than 360: it threw, and no list came. The list is 360 wide there.

## 0.1.0

The first release: Ant Design's parts for the computer and for the phone, in light, dark and compact.
