## 0.1.1

### Fixed

- A page in `BacklitScaffold` ends at the top of a phone's keyboard, so a field at its foot stays in sight. An app that
  padded the page for the keyboard itself has the room twice until it takes that out.
- An iPhone's swipe from the screen's start edge goes back from a `BacklitPageRoute`.
- A bottom sheet with a long content, or over the keyboard, keeps clear of a phone's status bar. Its title went behind
  the clock.

## 0.1.0

The first release of Backlit: buttons and panels in front of a wall with a lamp behind them, and fields, sliders and
switches as openings with the light inside.

- `BacklitApp` and `BacklitThemeData`, light and dark, with Hanken Grotesk for words and Overpass Mono for code.
- Light round what matters: the main action, the chosen place and what is running. A press pushes a panel to the wall, and
  its light gets narrow and bright.
- `BacklitEffects` turns the light down, or off, for the app, for one kind of component or for a single one.
  `BacklitLamps` holds its colours: six pairs of lamps, or your own.
- 109 parts on ui_core's behaviours, among them charts, date and time pickers, a command palette, and the small parts for
  chats and agents. Each has a page with an example in the docs.
- Every part works by finger, pointer, keyboard and screen reader, from right to left and at 200 % text, and follows
  Reduce Motion and Increase Contrast.
