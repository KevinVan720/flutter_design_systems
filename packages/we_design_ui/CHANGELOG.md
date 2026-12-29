## 0.1.1

### Fixed

- The description on pub.dev is short enough to be shown whole.
- New `colors` in `WeThemeData.copyWith` colour the text too. It kept the old ones: dark words on a dark page. The
  typeface, sizes, weights and colours you had set in the `textTheme` stay.
- `package:we_design_ui/we_design_ui.dart` exports ui_core's `RawNavigationMode`, `RawTapTargetScope` and
  `RawTapTargets`, which the README and the docs tell a page to use. It had to import ui_core for them.

## 0.1.0

The first release: WeUI's parts in light, dark and care mode, for phones and wide windows.
