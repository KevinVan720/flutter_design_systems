## The idea

Everything on the page is a neutral grey, and light lies in the edges. The edge near the pointer opens and shows its colours, and a press sends them along the edge. What is chosen, running or in use is lit from its lower edge.

The colours stand in separate patches with dark between them, so no two edges look the same.

## When to use it

**Use it** for an app that people work in for a while and that should still feel alive, such as a planner, an editor or a tool for developers.

**Use instead:**

- [Backlit](../backlit/) for a few large controls, such as a player or the controls of a home. Its light falls on the wall round a part.
- [Minimal](../minimal/) for the same calm page without coloured light.
- [Hologram](../hologram/) for an app that should look like science fiction.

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

What is wrong stays red with every set.

## Turn the light down

`AuroraEffects` says how much light there is. It has four ready sets: `full` is what an app starts with, `quiet` has half the light and suits pages people read for hours, `line` keeps only the bright line on the edge, and `plain` has none. Set it for the whole app, for one kind of part or for one part. The nearest one wins.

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
| `rise` | How high the colours of a lit part rise from its lower edge. |
| `falloff` | How fast the colours fade with their depth: 1 is a wide soft haze, 4 a thin glow close to the edge. |
| `drift` | How fast the colours of a running part move. |
| `curtain` | How high the curtain of light over a running panel hangs. |

Without light every state still shows: what is chosen has a brighter face, the main action a solid one, and what is wrong is red. People who ask their system for more contrast get this form whatever the app sets.

## Give the light room

- Let one thing on a page be lit at rest. A page has one main button.
- Mark a card as running only while something runs in it. Its colours drift for as long as it says so.
- Keep the greys neutral when you change them. A tinted grey dulls the light on it.

## Fingers and pointers

A finger has no hover, so on a phone an edge opens where it is pressed. Buttons are 44 high for a finger and 38 for a mouse. A tap reaches at least 44 by 44, also on small parts such as a checkbox or a page dot.
