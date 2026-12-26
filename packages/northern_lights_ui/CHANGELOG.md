## 0.1.0

The first release of Northern Lights: controls in neutral greys, with coloured light where something happens.

- `AuroraApp` and `AuroraThemeData`, light and dark, with Albert Sans for every word and Geist Mono for code.
- Light that follows the pointer, spreads under a press and rises in what is chosen, running or in use. A running panel
  has a drifting curtain of it.
- `AuroraEffects` turns the light down, or off, for the app, for one kind of part or for one part. `AuroraLights` holds
  its colours: six sets, or your own.
- `AuroraHost` for an app that stands on another app widget, `AuroraPageRoute` and `AuroraPage` for its pages, and
  `AuroraScaffold.branches` for places that keep their own pages.
- 109 parts on ui_core's behaviours, among them charts, date and time pickers, a command palette, and the small parts for
  chats and agents. The README lists them; each has a page with an example in the docs.
- Every part works by finger, pointer, keyboard and screen reader, from right to left and at 200 % text, and follows
  Reduce Motion and Increase Contrast.

### Fixed

- The phone's status bar has light signs over a dark page and dark ones over a light page, whatever the system's own
  mode.
