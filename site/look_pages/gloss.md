Buttons stand up from the page and lists and fields are pressed into it, so people see at once what can be used. It suits apps with one clear action on a page and values that are good to look at: a tracker, a player, a recipe book.

## Change the colours

Jade is the default. For your own accent colour, make both themes from it; `finish` tints the page and the panels as well. Success stays green whatever the accent colour is.

```dart
GlossApp(
  theme: GlossThemeData.from(gel: const Color(0xFF7A3E8E)),
  darkTheme: GlossThemeData.from(
    gel: const Color(0xFF7A3E8E),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the surfaces

`GlossThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `glaze` | How glossy buttons are: `GlossGlaze.glossy`, `candy`, `satin` or `matte`. |
| `pageTexture` | The page: `GlossPageTexture.plain`, `brushed`, `linen`, `pinstripes()`, or a picture with `decoration()`. |
| `wellDepth` | How deep lists and fields are pressed in. |
| `shapeScheme` | The corners. |
| `density` | How tall controls are. |
| `typeface`, `glyphs` | Your own typeface and icons. |
| `motion` | How things move. `GlossMotion.none` turns it off. |

Every component also has a `style`, for one of them or, from the theme, for all of its kind:

```dart
GlossButton(
  style: GlossButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component into your app and import `package:gloss_ui/gloss_parts.dart`, which has what it is drawn with.

## Build an app

`GlossAppShell` shows an app's main pages in a bar at the bottom of a phone, in a rail from 600 wide and in a sidebar from 1024. Each keeps its own pages; for go_router's `StatefulShellRoute` use `GlossAppShell.router`.

Each page is a `GlossScreen`: a top bar, the content, at most 1080 wide, and a `footer` for its main action. Rows go in a `GlossWell`, one object goes in a `GlossCard`.

A swipe on a `GlossSwipeRow` shows its actions, but nothing tells people with a mouse that it does. Give the row a `GlossMenu` with the same ones.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give an icon button a `tooltip` and other controls without text a `semanticLabel`.
- A focused control lights up instead of having an outline. Tab and the arrow keys reach all of them, and F6 moves between the navigation and the page.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(glossLoadFonts)`.
