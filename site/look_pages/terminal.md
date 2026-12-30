The chosen row is drawn in reverse, and actions show their keyboard shortcut. It suits a tool for people who like the keyboard, such as logs, a build server or a database.

## Change the colours

One accent colour is enough, for dark and for light mode:

```dart
TermApp(
  theme: TermThemeData.light(
    accent: const Color(0xFF1F6B3A),
  ),
  darkTheme: TermThemeData.dark(
    accent: const Color(0xFF8BD6A4),
  ),
  home: const HomePage(),
)
```

## Change the drawing

`TermThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `brackets` | Round buttons, checkboxes and the like, as in `TermBracketSet(button: TermBrackets.angle)`: `square`, `round`, `angle` or `none`. |
| `cursor` | The focus: a block, a bar, an underline or an outline, blinking or not. |
| `spinner` | What turns while something loads: `TermSpinnerFrames.braille`, `dots`, `line` or `pulse`. |
| `bars` | What meters and bar charts are drawn with: `TermBarGlyphs.blocks`, `shades`, `ascii`, `braille` or `dots`. |
| `crt` | The glow and lines of an old screen: `TermCrt.off`, `subtle`, `phosphor` or `amber`. |
| `pagePattern` | Stripes across the page, as on printer paper. |

Everything stands on the grid, so sizes are whole characters and corners can't be rounded. A `style` changes one component or, from the theme, all of its kind.

To change more, copy a component into your app and import `package:terminal_ui/terminal_parts.dart`, which has what it is drawn with.

Icons are characters too, such as `✓` or `›`, so no icon package is needed.

## Build an app

`TermScaffold` shows an app's main pages in a line at the bottom of a phone, in a rail from 600 wide and in a frame at the side from 1100. With `TermScaffold.branches` each keeps its own pages.

Each page is a `TermScreen`, whose body scrolls by itself. Put the main action in its `actions` as a `TermButton.filled` with a `shortcut`, or under the last field of a form.

Terminal's fields don't take part in a `Form`: check the answers when the button is pressed and give each problem to its field's `errorText`. `showTermConfirmDialog` asks a question to answer with y or n.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- The cursor shows the focus: a block over the control. Tab and the arrow keys reach every control.
- Success, errors and warnings have a sign as well as a colour.
- Terminal's own texts come in English, Arabic and German: `TermLocalizations.supportedLocales`.
- The area that takes a tap is two lines high for a finger, one for a mouse.

In a widget test that draws text, load the fonts first: `setUpAll(termLoadFonts)`.
