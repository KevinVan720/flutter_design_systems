The pixel typeface is for titles and buttons, and a clear one is for what people read. It suits a tool with several things open side by side, or an app that remembers old computers.

## Two old systems

`RetroDesktopAppearance.platinum`, the default, has round buttons, striped title bars and a watch while the app is busy. `RetroDesktopAppearance.chisel` has square buttons with a double bevel, solid title bars and an hourglass.

## Change the colours

The windows are grey on an indigo desktop. For a highlight of your own make a theme for light and one for dark mode:

```dart
RetroDesktopApp(
  theme: RetroDesktopThemeData.from(
    primary: const Color(0xFF00626F),
    brightness: Brightness.light,
  ),
  darkTheme: RetroDesktopThemeData.from(
    primary: const Color(0xFF5FD3E0),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`RetroDesktopThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `desktop` | The pattern behind the windows: `RetroDesktopPattern.dither`, `solid()`, `checker`, `bricks`, `weave` or a picture. |
| `titleBar` | Title bars: stripes, a band, a gradient, dots or plain. |
| `bevel` | The edges: how deep, and hard or soft. |
| `busy` | The watch or the hourglass. |
| `scrollArrows` | Where the arrows of a scroll bar are. |
| `strokes` | How thick the lines are. |
| `focus` | How the focus shows. |
| `shapes` | The corners. |
| `typeface` | Your own typefaces. |

Every component has a `style`, which changes one of them or, from the theme, all of its kind.

To change more, copy a component into your app and import `package:retro_desktop_ui/retro_desktop_parts.dart`, which has what it is drawn with.

## Build an app

`RetroDesktopAppShell` shows an app's main pages in a bar at the bottom of a phone and in the menu bar across the top from 1024 wide. With `RetroDesktopAppShell.branches` each keeps its own pages.

Each page is a `RetroDesktopScaffold`. With a `RetroDesktopDesktop` as its body the page is made of windows: side by side on 12 columns from 1024 wide, one under the other on a phone. Name the most important window in `active`; only that one has a striped title bar.

A window's commands go in its `toolbar` and its counts in its `status`. Fields take part in a `RawForm`, whose `submit()` checks them and shows each error under its field.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A ring, or a dotted frame in Chisel, shows the focus. Tab and the arrow keys reach every control.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(retroDesktopLoadFonts)`.
