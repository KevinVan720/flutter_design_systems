## 1.0.1

### Fixed

- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.

## 1.0.0

The names stay as they are until 2.0. Some change once more before that, so that a part, a parameter or a style is called
the same in every look.

### Added

- `clearable` on `WeDateTimePicker`: the calendar has a button that takes the day and the time away.
- `WeThemeData.lerp`: a theme between two, for an animation from one to the other.

### Fixed

- A style's `side` and `shadows` are drawn round the box of a part, in place of its own line and shadow. They had no
  effect. A calendar, a table, a tab, a row and a link have no box and take neither; in a theme a button of words alone
  does not either.

### Moving from 0.x

Set the constraint to `^1.0.0` and run `dart fix --apply`. It makes these changes:

| 0.x | 1.0 |
| --- | --- |
| `WeButton.wide` | `expand` |
| `WeSegmentedButton.expanded`, `WeToggleGroup.expanded`, `WeButtonGroup.expanded` | `expand` |
| `WePagination.count` | `pageCount` |
| `WeStepProgress.current` | `currentStep` |
| `WeRadioGroup.legendText`, `WeCheckboxGroup.legendText` | `labelText` |
| `WeListTile.arrow` | `showChevron` |
| `WeThemeData.stepStyle` | `stepProgressStyle` |
| `WeThemeData.toggleStyle` | `toggleGroupStyle` |

These are yours to make; the analyzer names each place:

| 0.x | 1.0 |
| --- | --- |
| `WeStatusView(icon: WeIcons.folder)` | `icon: const WeIcon(WeIcons.folder)`: any widget can be the icon |
| `WeDateTimePicker.onChanged` with a `DateTime` | with a `DateTime?`: null when the day and the time are cleared |
| `RenderWeSurface` | not in the library any more: it had no use outside |

## 0.1.1

### Added

- A skill for coding agents, `we-design-ui-screens`: which part to use for what, their names and parameters, what
  makes a screen WeUI, and a checklist. `dart run skills@ get --skill we-design-ui-screens` puts it in your app.

### Fixed

- The description on pub.dev is short enough to be shown whole.
- New `colors` in `WeThemeData.copyWith` colour the text too. It kept the old ones: dark words on a dark page. The
  typeface, sizes, weights and colours you had set in the `textTheme` stay.
- `package:we_design_ui/we_design_ui.dart` exports ui_core's `RawNavigationMode`, `RawTapTargetScope` and
  `RawTapTargets`, which the README and the docs tell a page to use. It had to import ui_core for them.
- A toast with an icon and an action has the action under its words, all of it in the middle. It stood beside the icon and
  the words, on the line of neither.

## 0.1.0

The first release: WeUI's parts in light, dark and care mode, for phones and wide windows.