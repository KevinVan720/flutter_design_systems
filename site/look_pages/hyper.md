## The idea

A page is a pale grey ground with white cards on it. Little is drawn: no lines round things, and one blue for what is on and for the main action.

The character is in how it moves and in what floats. The name of a page is large and shrinks into the bar as you read on. A button grows into its menu. On a page with a picture, cards and bars turn to glass by themselves.

## When to use it

**Use it** for an app on a phone that people open many times a day, such as weather, music, notes or the settings of a device, and for its tablet and desktop windows.

**Use instead:**

- [{frosted}](../frosted/) for glass panels everywhere, on a plain page too.
- [Minimal](../minimal/) for a website or a tool on a desktop that should not call attention to itself.
- [{material_expressive}](../material_expressive/) for an app that should feel at home on Android.

## A page with a large title

`HyperSliverAppBar` is the first sliver of a page that scrolls. A search field under the title folds away first, then the title shrinks into the bar. `HyperSliverPage` holds what comes after it: it keeps 12 at the sides on a phone, and is at most 1200 wide in a large window.

```dart
CustomScrollView(
  slivers: [
    const HyperSliverAppBar(
      title: Text('Notes'),
      searchField: HyperSearchField(),
    ),
    HyperSliverPage(
      sliver: HyperSliverListGroup(
        itemCount: notes.length,
        itemBuilder: (context, i) => HyperListTile(
          title: Text(notes[i].title),
          onTap: () => open(notes[i]),
        ),
      ),
    ),
  ],
)
```

## A bar that floats

`HyperScaffold` puts the places of an app in a bar that floats over the page, with room for one round button beside it. A finger can carry the pill from place to place. From 760 wide the places stand in a list at the side.

For a bar that stands at the foot from side to side, set it for the whole app:

```dart
HyperThemeData.light(
  bar: HyperBarPlace.fixed,
)
```

## Menus that grow out of what opens them

The button of a `HyperMenu` turns into the menu, and back when it closes. A `HyperListTile.choice` shows what is chosen at its end and opens the choice over itself.

## Glass over a picture

Give a page a picture with `HyperScene`, or the `backdrop` of `HyperScaffold`. Cards, buttons, fields and bars on it are glass, and the edge of a card bends the picture behind it. On a plain page the same parts are solid, so there is nothing to change in them.

```dart
HyperScene(
  backdrop: HyperBackdrop(
    shade: const Color(0xFF2A4C80),
    picture: Image.asset(
      'assets/sky.webp',
      fit: BoxFit.cover,
    ),
  ),
  child: const Weather(),
)
```

With a `shade`, a deep colour out of the picture, everything is glass of that colour and words are white. Without one the page keeps its light or dark look over the picture, as in a gallery.

## Turn it up or down

`HyperFeel` holds the feel of the parts. Set it for the whole app, for one kind of part or for one part. The nearest one wins, value by value.

```dart
// The whole app.
HyperThemeData.light(
  feel: const HyperFeel(corners: 0.5),
)

// Every card.
HyperThemeData.light(
  cardStyle: const HyperFeel(
    give: HyperGive.sink,
  ).asStyle(),
)

// One card.
HyperCard(
  style: const HyperFeel(
    give: HyperGive.none,
  ).asStyle(),
  onTap: open,
  child: const Text('This week'),
)
```

| Value | What it changes |
| --- | --- |
| `accent`, `onAccent` | The colour of what is on, what is chosen and the main action, and the words on it. |
| `corners` | How round the corners are: 1 as designed, 0.5 half as round, 0 square. |
| `smooth` | How softly a corner runs into the sides: 1 as designed, 0 a plain quarter circle. |
| `give` | What a card does under a finger: `both` sinks and tilts towards it, `sink` and `tilt` do one of them, `none` only gets darker. |
| `press` | How much darker a part gets under a finger or a pointer: 2 is twice as much, 0 not at all. |
| `lift` | How strong the shadow is under what floats: 0 has none. |
| `glass` | The glass of bars, menus, dialogs and of cards over a picture. |

`HyperGlass` has three ready sets. `full` is what an app starts with, `quiet` is milkier with a flat edge, and `off` is solid. A set of your own changes only the values it gives:

| Value | What it changes |
| --- | --- |
| `color` | The colour the glass is tinted with. |
| `tint` | How much of that colour covers what is behind: 0 is clear, from about 2 nothing shows through. |
| `blur` | How far what is behind is blurred. |
| `vividness` | How strong the colours behind come through: at 0 they are grey. |
| `rim` | How bright the thin line round the glass is. |
| `light` | How bright the light is that wells up under a finger. |
| `bend` | How far the edge of a card bends the picture behind it: 0 is a flat edge. |
| `bendDepth` | How wide that edge is. |

Every number except those of the colours is a multiple: 1 is the look as designed.

The theme also takes a `density`, which makes rows and controls lower, and a `typeface` of your own. For other greys, change the colours and give the words the same ones:

```dart
final colors = HyperColors.light.copyWith(
  page: const Color(0xFFFFFFFF),
  card: const Color(0xFFF2F2F2),
);

HyperThemeData.light().copyWith(
  colors: colors,
  textTheme: HyperTextTheme.from(colors),
)
```

People who ask their system for more contrast get solid parts with an outline, whatever the app sets. Flutter does not pass on a system's wish for less transparency, so an app that offers that choice sets `glass: HyperGlass.off` for it. With Reduce Motion nothing grows, tilts or shines.

## Rows belong on a card

A `HyperListTile` has no ground of its own. Put rows in a `HyperListGroup`, also when there is only one, and use `HyperSliverListGroup` for a long list.

## Fingers and pointers

Under a finger a row gets darker and a card sinks. With a mouse rows and buttons get a little darker as you point at them. In a window at least 760 wide titles are small from the start, and from 600 dialogs stand in the middle instead of at the lower edge.
