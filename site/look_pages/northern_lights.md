The colours come in patches with dark between them, so no two edges are alike. It suits an app that people work in for a while, such as a planner, an editor or a tool for developers.

## The colours of the light

Six sets come with the package:

- **Boreal** has all the colours of the sky. It is the one an app starts with.
- **Storm** is red and amber with a little violet.
- **Dusk** is blue and violet.
- **Moon** is white.
- **Fjord** is green and teal.
- **Heather** is pink and violet.

Choose one for the app, or give colours of your own. An edge holds eight, and a shorter list repeats:

```dart
AuroraThemeData.dark(lights: AuroraLights.fjord)

AuroraThemeData.dark(
  lights: AuroraLights.from(const [
    Color(0xFFFFB020),
    Color(0xFFFF5C7A),
    Color(0xFF5B8CFF),
  ]),
)
```

Errors stay red with every set.

## Turn the light down

`AuroraEffects` says how much light there is. It has four ready sets: `full` is what an app starts with, `quiet` has half the light and suits pages people read for hours, `line` keeps only the bright line on the edge, and `plain` has none. Set it for the whole app, for one kind of component or for one. The nearest one wins.

```dart
// The whole app.
AuroraThemeData.dark(
  effects: AuroraEffects.quiet,
)

// Every switch.
AuroraThemeData.dark(
  switchStyle: AuroraEffects.plain.asStyle(),
)

// One button.
AuroraButton.primary(
  style: const AuroraEffects(
    light: 0.5,
  ).asStyle(),
  onPressed: save,
  child: const Text('Save'),
)
```

A set of your own changes only the values it gives:

| Value | What it changes |
| --- | --- |
| `light` | How bright the light is: 1 as designed, 0 none. |
| `reach` | How far the colours come in from an edge that opens. |
| `rise` | How high the colours rise from the lower edge of something lit. |
| `falloff` | How fast the colours fade with their depth: 1 is a wide soft haze, 4 a thin glow close to the edge. |
| `drift` | How fast the colours of something running move. |
| `curtain` | How high the curtain of light over a running panel hangs. |

Without light every state still shows: what is chosen is brighter, the main action a solid one, and an error is red. People who ask their system for more contrast get this form whatever the app sets.

## Give the light room

- Let one thing on a page be lit all the time. A page has one main button.
- Mark a card as running only while something runs in it. Its colours drift for as long as it says so.
- Keep the greys neutral when you change them. A tinted grey dulls the light on it.

## Fingers and pointers

A finger has no hover, so on a phone an edge opens where it is pressed. Buttons are 44 high for a finger and 38 for a mouse. A tap reaches at least 44 by 44, also on something small such as a checkbox or a page dot.

## Build an app

`AuroraScaffold` shows an app's main pages in a floating bar at the bottom of a phone, in a rail on a tablet and in a column with names on a desktop. With `AuroraScaffold.branches` each keeps its own pages.

There is no component for a whole page: put an `AuroraAppBar` over a scroll view, and keep its content at most 1200 wide, or 760 for a form. `AuroraTextField` takes part in Flutter's `Form`.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A line of light on the edge shows the focus. Tab and the arrow keys reach every control.
- With Reduce Motion the light stands still.

In a widget test that draws text, load the fonts first: `setUpAll(auroraLoadFonts)`.
