# polariscope_ui

Flutter controls moulded in clear plastic and seen between polarisers. Stress shows as interference colour: each
piece holds the bands it was moulded with, and a touch bends them and grows new orders that relax as it lifts. Dark
mode is the dark field, light mode the light field. Labels stay solid on annealed plastic under any load and read over
every band.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/desktop_light.webp" width="71.9%" alt="Polariscope on a 1024 × 768 desktop in light mode: a board of tasks, those in work on clear plastic with bands of pale rainbow colour.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/phone_light.webp" width="26%" alt="Polariscope on a 402 × 874 phone in light mode: the running timer on a plate of clear plastic that holds pale rainbow bands.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Polariscope on a 1024 × 768 desktop in dark mode: projects on clear plates that glow in bands of colour on black.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/phone_dark.webp" width="26%" alt="Polariscope on a 402 × 874 phone in dark mode: the running timer on a plate that glows in bands of colour on black.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope) · [API
reference](https://pub.dev/documentation/polariscope_ui/latest/)

## Install

```sh
flutter pub add polariscope_ui
```

The material's shader, its typefaces (Archivo, and Azeret Mono for code) and its icons come with the package.

The package carries a skill that tells a coding agent which part to use and what makes a screen look like Polariscope:
`dart run skills@ get --skill polariscope-ui-screens` puts it in your app. In an app with no folder of your agent yet,
add `--agent claude`, `cursor`, `codex` or another the command lists.

## A first app

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

void main() => runApp(
  PolariscopeApp(
    title: 'Hello',
    theme: PolariscopeThemeData.light(),
    darkTheme: PolariscopeThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: PolariscopeButton.primary(
          onPressed: () => showPolariscopeToast(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

The pictures are Stint's Today screen in the example, `example/lib/stint/today.dart`.

## The material

Every part is one draw of one fragment program: the plastic's stress field, read through a Michel-Lévy table of
interference colours. Each piece holds the stress it was moulded with: bands that run in from where the melt came in
and crowd toward its edges, its middle left clear for the words. A mouse resting on the plastic loads it softly where
it is; a press raises that same load, so the bands already there bend, crowd and part round it and new orders grow out
of them; a drag carries it, and a release eases it back; a popup opens unloaded. A keyboard focus calms the bands under
a tint plate into its colour; an error cuts a notch into the part's starting edge, where the stress gathers. A primary
action and a selection are printed in ink on the plastic, inside a clear margin: the ink carries the bands in its own
shades and keeps to its words' side of the light, and a destructive action's red ink filters them, so it shows bands
of deeper red and stays red under a press. Corners inside corners share their centres: the ink in its part, a
selected row in its card, a segment in its track.

A piece (a card, a dialog, a sheet, a menu, a bar) is one cast sheet: the keys, fields and chips inside it show its
bands at their place, running on across their outlines, through their own dye if they have one, and a press on one
bends the piece's bands round it. A `PolariscopeMergeScope` round a part, or round a whole subtree, makes the parts in
it pieces of their own (`PolariscopeMerge.separate`), and the theme chooses for every part of a kind:

```dart
PolariscopeThemeData.light().copyWith(
  merges: const PolariscopeMerges(
    byKind: {PolariscopeCard: PolariscopeMerge.separate},
  ),
)
```

On the web the first frame waits, up to three seconds, until the program is loaded, and draws it once by itself, so the
browser builds it before the page shows. What the parts draw only on a touch is drawn once soon after, too faint to be
seen, so a first touch doesn't wait either.

`PolariscopeEffects` sets how much colour the plastic shows: `vivid`, `standard` (the default), `quiet` and `plain`,
or your own `orders`, `press`, `silhouette` and `bands`. `PolariscopeBands` tunes the bands at rest: their `strength`,
how much of a piece they `cover`, their `width`, how many `colors` they run through, how far they `shift` as the
pointer moves or the page scrolls, and how fast they `drift` by themselves (Vivid's wander; the others are still). A
card takes its own:

```dart
PolariscopeThemeData.light(
  effects: PolariscopeEffects.standard.copyWith(
    bands: const PolariscopeBands(strength: 0.4, cover: 0.4),
  ),
)

PolariscopeCard(bands: PolariscopeBands.rich, child: hero)
```

Text stays solid in every one, and Reduce Motion lands every load at once and keeps the bands still.

`example/lib/presets/polariscope_presets.dart` builds four presets from these settings, as code to copy: Vivid, Quiet,
Plain and Amber (an amber dye and calm bands).

## One part, one kind, the whole app

Every part takes a `PolariscopeStyle`: the ink its face is printed in or the plate it is, its words, corners, padding,
least size, and its own light. The nearest one wins, field by field: the part's own `style`, then its kind's on the
theme (`cardStyle`, `textFieldStyle`, `chipStyle`, …), then Polariscope's drawing. Each part's `style` lists what it
follows.

```dart
// This button.
PolariscopeButton(
  style: PolariscopeBands.rich.asStyle(),
  onPressed: start,
  child: const Text('Start'),
)

// Every plain button.
PolariscopeThemeData.dark().copyWith(
  buttonStyle: PolariscopeBands.none.asStyle(),
)

// Every card, with square corners.
PolariscopeThemeData.dark().copyWith(
  cardStyle: const PolariscopeStyle(
    borderRadius: WidgetStatePropertyAll(BorderRadius.all(Radius.circular(4))),
  ),
)
```

What you put in a part (a card's content, a dialog's buttons, a row's switch) keeps the app's own theme; plain words take
the part's ink.

`PolariscopeBands.asStyle()` sets the bands a part shows at rest, `PolariscopeEffects.asStyle()` all of its light, the
press included. On an ink of your own the words are black or white, whichever reads, and so they are on a plate or a field
of your own that the theme's words don't read on; give a `foregroundColor` to choose them yourself.

`density` makes the controls lower and narrower (`PolariscopeDensity.compact` takes 8 from a height), and `motion` sets
how fast the plastic answers:

```dart
PolariscopeThemeData.dark().copyWith(
  density: PolariscopeDensity.compact,
  motion: const PolariscopeMotion(release: Duration(milliseconds: 500)),
)
```

## An accent dye

The plastic is clear by default. A dye moulds the parts that carry meaning in tinted resin: the ink of primary actions
and selections, a switch that is on, a chosen radio, a link's underline, the focus glow and a chart's first series. All
light through dyed resin passes the dye, so a press on it shows fringes in the dye's own colours. Plates, plain keys and
danger's red stay as they are, and the words on the dyed ink read in dark and light mode.

```dart
PolariscopeApp(
  theme: PolariscopeThemeData.light(dye: PolariscopeDye.amber),
  darkTheme: PolariscopeThemeData.dark(dye: PolariscopeDye.amber),
  home: const Home(),
)
```

`PolariscopeDye.amber` and `PolariscopeDye.blue` are ready; `PolariscopeDye(color)` dyes with any colour.

## Your own palette

Polariscope ships one palette in light and dark mode. Build your own from a few colours; the rest follow:

```dart
PolariscopeApp(
  theme: PolariscopeThemeData.from(
    brightness: Brightness.light,
    key: const Color(0xFF1F4E79),
  ),
  darkTheme: PolariscopeThemeData.from(
    brightness: Brightness.dark,
    key: const Color(0xFF9CC3E6),
  ),
  home: const Home(),
)
```

## Tap targets

A finger's tap reaches 32 by 32 at the least, the height of Polariscope's small button and its chips, and a pointer's 24
by 24 (`PolariscopeTheme.tapTargets`). A control drawn smaller (a field's key, a page dot, a link) takes a tap over that
much round its face; the rest keep their drawn size and spacing. For a platform's guideline put ui_core's
`RawTapTargetScope` round the app, and Polariscope keeps it:

```dart
RawTapTargetScope(
  targets: RawTapTargets.material, // 48 for a finger; RawTapTargets.cupertino is 44
  child: PolariscopeApp(theme: PolariscopeThemeData.light(), home: const Today()),
)
```

## What's inside

| Group | Parts |
|---|---|
| App and navigation | app, scaffold, app bar, navigation bar, navigation rail, tab bar, breadcrumb, pagination, page dots, menu bar, toolbar, split view, page route |
| Actions | button, icon button, floating action button, button group, split button, toggle group, segmented control, link, chip, keyboard key, slide to confirm, hold to confirm |
| Text and value input | text field, password field, search field, number field, one-time code field, tag input, combobox, select, slider, range slider, rating, colour picker, file upload, mentions |
| Choices | checkbox, checkbox group, radio group, switch |
| Dates and times | calendar, date field, date picker, date range picker, date and time picker, time field, dial picker, wheel picker, ruler picker |
| Lists and data | list tile, list group, section header, reorderable list, swipe actions, table, data table, tree, timeline, description list, accordion, disclosure, animated rows, followed list, code block, sound bars, board |
| Containers | card, media, carousel, scroll area, divider, avatar, avatar group, badge, tag, stat, thumbnail |
| Overlays | dialog, sheet, side sheet, action sheet, menu, context menu, popover, hover card, tooltip, command palette, tour, text selection menu, image viewer |
| Feedback | toast, banner, progress bar, step progress, spinner, skeleton, meter, gauge, refresh indicator, status view, chat bubble, work mark, swap, counter, arriving text |
| Charts | line, area, bar, scatter and donut charts, heatmap, sparkline |

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.18.0.

## Licence

BSD 3-Clause. The typefaces (SIL Open Font License 1.1) carry their own licences; see
[THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
