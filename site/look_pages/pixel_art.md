Things move in steps, and nothing is round or faded. It suits a game, or an app that should look like one, such as a timer or a pet to care for.

## Change the size of a pixel

One pixel of the drawing is 2 wide. Lines, corners, icons, letters and gaps all follow `pixelSize`: 1.5 is fine, 3 is coarse and 4 is for a title screen. At 3 a phone has room for about 20 letters in a line.

```dart
PixelThemeData(
  pixelSize: 3,
  relief: const PixelRelief(
    band: 3,
    light: false,
  ),
  density: const PixelDensity(
    horizontal: 1,
    vertical: 1,
  ),
)
```

`relief` holds the edge under a button, the shading, the light and the shadow of a window, and `density` adds pixels round a label.

## Change the colours

```dart
PixelApp(
  theme: PixelThemeData.from(
    brightness: Brightness.light,
    fill: const Color(0xFF2E9A4A),
  ),
  darkTheme: PixelThemeData.from(
    brightness: Brightness.dark,
    fill: const Color(0xFF7CFFB2),
  ),
  home: const HomePage(),
)
```

## Change the drawing

`PixelEffects.full`, `quiet` and `plain` go from the most shading to none. `asStyle()` sets one of them for one component or, from the theme, for all of its kind:

```dart
PixelButton(
  style: PixelEffects.plain.asStyle(),
  onPressed: start,
  child: const Text('Start'),
)
```

To change more, copy a component into your app and import `package:pixel_art_ui/pixel_art_parts.dart`, which has what it is drawn with.

## Other scripts

The pixel typefaces have Latin, Greek, Cyrillic, Vietnamese, Hebrew, Arabic and Thai letters. Chinese, Japanese, Korean and others take the typefaces of the device, which are smooth. To use a pixel typeface of your own for them, add it to the app's `pubspec.yaml` and name it here:

```dart
final text = PixelTextTheme.standard().apply(
  fontFamilyFallback: const ['My Pixel CJK'],
);

PixelApp(
  theme: PixelThemeData.light().copyWith(
    textTheme: text,
  ),
  darkTheme: PixelThemeData.dark().copyWith(
    textTheme: text,
  ),
  home: const HomePage(),
)
```

## Build an app

`PixelScaffold` shows an app's main pages in a bar at the bottom of a phone, in a rail from 600 wide and in a column of rows from 1024. With `PixelScaffold.branches` each keeps its own pages.

There is no component for a whole page: put a `PixelAppBar` over a scroll view, and keep its content at most 1200 wide, or 760 for a form. Fields take part in a `RawForm`, whose `submit()` checks them and shows each error under its field.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A frame of pixels round the control shows the focus. Tab and the arrow keys reach every control.
- The area that takes a tap is at least 32 by 32. For the 48 of Android or the 44 of iOS put a `RawTapTargetScope` round the app.

In a widget test that draws text, load the fonts first: `setUpAll(pixelLoadFonts)`.
