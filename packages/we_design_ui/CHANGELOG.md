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