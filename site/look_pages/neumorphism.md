What can be pressed is raised, what holds something or is chosen is pressed in, and the accent colour shows what is on. It suits an app with a few large controls, such as a timer, a player or a heating control.

## Change the colours

Two colours make a theme: the background, which every component has, and the accent. Take a pale, slightly tinted grey for the background, as no light shows on white or black:

```dart
NeumorphicApp(
  theme: NeumorphicThemeData.from(
    background: const Color(0xFFE3E9E3),
    pigment: const Color(0xFF14694F),
  ),
  darkTheme: NeumorphicThemeData.from(
    background: const Color(0xFFE3E9E3),
    pigment: const Color(0xFF14694F),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change light and shadow

`relief` sets how far everything stands out and how strong its light and shadow are, for the whole app:

```dart
NeumorphicThemeData.light().copyWith(
  relief: const NeumorphicReliefStyle(
    distance: 1.5, // 1 as designed, 0 flat
    intensity: .7, // 1 as designed, 0 none
  ),
)
```

At 0 a thin outline takes the place of the shadow, so every control can still be seen. The light comes from the top left, and from the top right in a language that reads from right to left.

A card on a card has no second shadow. To draw it as if it stood alone, give the `NeumorphicCard` `merge: NeumorphicMerge.separate`.

## Change the rest

`NeumorphicThemeData.copyWith` also takes these:

| Value | What it changes |
| --- | --- |
| `shapeScheme` | The corners. |
| `density` | How tall controls and rows are. |
| `typeface`, `glyphs` | Your own typefaces and icons. |
| `motion` | How things move. |
| `buttonStyle`, `cardStyle` and more | Every component of one kind. |

A component's own `style` changes that one, and wins over the theme:

```dart
NeumorphicButton(
  style: const NeumorphicReliefStyle(
    intensity: .5,
  ).asStyle(),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component into your app and import `package:neumorphism_ui/neumorphism_parts.dart`, which has what it is drawn with.

## Build an app

`NeumorphicAppShell` shows an app's main pages in a bar at the bottom of a phone and in a sidebar from 1024 wide. With `branches` each keeps its own pages.

Each page is a `NeumorphicScaffold`: a top bar, the content, at most 1264 wide, and a `footer` for its main action. Its body scrolls by itself. Put what is on it in `NeumorphicSections`, one under the other, or in a `NeumorphicRow`, side by side: both leave the room that a soft shadow needs.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A focused control stands out further, or is pressed in deeper, instead of having an outline. Tab and the arrow keys reach every control.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(neumorphicLoadFonts)`.
