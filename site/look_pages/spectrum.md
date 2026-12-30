Colour is kept for what people make and for the one button that a page is for. It suits an app in which people create or manage things, such as an editor or a library of pictures.

## Choose the button

A `SpectrumButton` has round ends and decides something, such as Save or Publish. Give the main one on a page `SpectrumButtonVariant.accent`. A `SpectrumActionButton` is square and is a tool, such as Bold or Filter.

Checkboxes, switches and sliders are black when they are on, so that they don't compete with the work. With `emphasized: true` the ones that matter most take the accent colour.

## Change the colours

The accent is blue. Take one of the eighteen hues, or a colour of your own:

```dart
SpectrumThemeData.light(accent: SpectrumHue.indigo)

SpectrumThemeData.light(accentColor: const Color(0xFF7A3FF2))
```

## Two sizes

Everything is a quarter larger on a phone and a tablet than on a desktop. You can set one size for the whole app:

```dart
SpectrumThemeData.light(scale: SpectrumScale.large)
```

Many components also have a `size` from `SpectrumSize.xs` to `SpectrumSize.xl`. Use small ones in a panel and large ones where a page has little else.

## Change the rest

`corners` and `typeface` change the whole app, and a `style` changes one component or, from the theme, all of its kind:

```dart
// Every card.
SpectrumThemeData.light(
  corners: const SpectrumCorners.all(4),
  cardStyle: SpectrumStyle.from(
    borderRadius: BorderRadius.circular(4),
  ),
)

// One card.
SpectrumCard(
  style: SpectrumStyle.from(
    backgroundColor: const Color(0xFFF3F3F3),
  ),
  title: const Text('Harbour film'),
)
```

## Build an app

`SpectrumScaffold` shows an app's main pages in a bar at the bottom of a phone, in a column of icons from 600 wide and with their names from 1000. With `SpectrumScaffold.branches` each keeps its own pages.

Put a page's content in a `SpectrumSliverPage`. It is at most 1200 wide; give a form or a page of settings `maxWidth: 760`.

## Work with an agent

`SpectrumPromptField` is where people write to an agent. Soft colours lie in it, and they move while the agent works. They leave while someone writes.

```dart
SpectrumPromptField(
  hintText: 'Ask about the film',
  sendLabel: 'Send',
  onSubmitted: ask,
  isGenerating: working,
  stopLabel: 'Stop',
  onStop: stop,
)
```

`SpectrumPixelLoader` shows what an agent is doing with small pictures made of squares.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give a button that only has an icon a `semanticLabel`.
- A blue ring shows the focus. Tab and the arrow keys reach every control.

In a widget test that draws text, load the fonts first: `setUpAll(spectrumLoadFonts)`.
