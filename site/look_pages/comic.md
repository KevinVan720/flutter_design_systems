Buttons jump rather than glide, and what somebody says is in a balloon that points at them. It suits an app that tells a story or wants to make people smile, such as a game, a club or a diary.

## Change the colours

The ink is yellow, pink and blue on warm paper. `ComicThemeData.from` makes a theme from one colour of yours, with outlines, status and chart colours that go with it:

```dart
ComicApp(
  theme: ComicThemeData.from(
    primary: const Color(0xFF1F6FA8),
    brightness: Brightness.light,
  ),
  darkTheme: ComicThemeData.from(
    primary: const Color(0xFF1F6FA8),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the drawing

`ComicThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `pen` | What the lines are drawn with: a technical pen, a brush, a marker or a nib (`ComicPen`). |
| `screen` | The shade: `ComicDots`, `ComicLines`, `ComicCrosshatch`, `ComicStipple` or `ComicScreen.flat`. |
| `print` | Where the shadow falls, how deep it is and its colour. |
| `focusForm` | How the focus shows: the control pops up, or has a ring. |
| `shapeScheme` | The corners, the thickness of the lines and the depth. |
| `typeface` | `ComicTypeface`, one for titles and one for text. |
| `density` | How tall controls are: `ComicDensity.standard`, `comfortable` or `compact`. |
| `motion` | How things move. `ComicMotion.none` stops it. |
| `glyphs` | Your own icons. |

A `style` changes one component or, from the theme's `components`, all of its kind. A balloon can be round, oval, a cloud or jagged:

```dart
ComicStyle(
  shape: WidgetStatePropertyAll(
    ComicBalloonBorder(
      form: ComicBalloonForm.cloud,
    ),
  ),
)
```

To change more, copy a component into your app and import `package:comic_ui/comic_parts.dart`, which has what it is drawn with.

## Build an app

`ComicAppShell` shows an app's main pages in a bar at the bottom of a phone, in a rail from 600 wide and as links at the top from 1024. With `ComicAppShell.branches` each keeps its own pages.

Each page is a `ComicScaffold`. Its body scrolls by itself; give a form `maxWidth: 760`.

`ComicSwipeActions` hides a row's actions behind it, so give people with a mouse a button for them too.

`ComicTextField` and `ComicDateField` take part in a `RawForm`. For other controls check the value when the form is sent and give the problem to `errorText`.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- The focused control pops up from the page. Tab and the arrow keys reach every control.
- The lettering has Latin letters only. Other scripts take the typefaces of the device.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(comicLoadFonts)`.
