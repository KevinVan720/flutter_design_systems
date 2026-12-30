# streamline_ui

Flutter controls in 1930s-50s streamline chrome: polished bezels and trim, vitreous enamel panels and cast catalin keys
that travel into their bezels when pressed, lit from behind by one warm lamp. Day is cream enamel and silver chrome; the
Dark mode is navy enamel, with chrome that reflects a dark sky and brass lamps.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/streamline_ui/screenshots/desktop_light.webp" width="71.9%" alt="Streamline on a 1024 × 768 desktop in light mode: the running timer on a chrome-rimmed dial, the day's plan as stops on a line, a red Stop button.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/streamline_ui/screenshots/phone_light.webp" width="26%" alt="Streamline on a 402 × 874 phone in light mode: chrome keys for Timesheet and Report, the week's hours in red, and each day as a line.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/streamline_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Streamline on a 1024 × 768 desktop in dark mode: the days of a week as lines with blocks of work on navy enamel, under chrome keys.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/streamline_ui/screenshots/phone_dark.webp" width="26%" alt="Streamline on a 402 × 874 phone in dark mode: the running timer on a chrome-rimmed dial, over an orange Stop button.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=streamline) · [API
reference](https://pub.dev/documentation/streamline_ui/latest/)

## Install

```sh
flutter pub add streamline_ui
```

The typefaces (Jost, Courier Prime for code, and Noto Kufi Arabic for Arabic, Persian and Urdu) and the icons come with
the package.

The package carries a skill that tells a coding agent which part to use and what makes a screen look like Streamline:
`dart run skills@ get --skill streamline-ui-screens` puts it in your app. In an app with no folder of your agent yet,
add `--agent claude`, `cursor`, `codex` or another the command lists.

## A first app

```dart
import 'package:streamline_ui/streamline_ui.dart';

void main() => runApp(
  StreamlineApp(
    title: 'Hello',
    theme: StreamlineThemeData.light(),
    darkTheme: StreamlineThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: StreamlineButton.primary(
          onPressed: () => showStreamlineToast(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## The material

Every state is something the object itself does. A key is cast catalin seated in a chrome bezel: a press drives it into
the bezel and a release lets it spring back, with no lift and no shadow change. Chrome and enamel are hard, so a mouse
over a part shows only the lamp's reflection: one soft light under the pointer, there only while it hovers. Keyboard focus
lights the gap round the part with the one warm lamp. A switch is a rocker, the side that is down is the state, and the
O and I engraved on it say so without colour. Every state reads in greyscale, and colour changes ease.

Parts are painted on the canvas, with no image assets. At rest nothing animates, and a hover repaints only the part under
the pointer. On the web one small shader paints them all, so a first visit has little to compile. Light falls from the
top start corner, so in a right-to-left app the highlights and shadows mirror.

`StreamlineEffects` sets how much the chrome shines: `vivid`, `standard` (the default), `quiet` (satin chrome) and
`plain` (brushed chrome, no reflection, no ornament), or your own `finish`, `reflection`, `glossReflection`, `ornament`
and `lampGlow`. Focus shows in every one.

```dart
StreamlineApp(
  theme: StreamlineThemeData.light(effects: StreamlineEffects.quiet),
  darkTheme: StreamlineThemeData.dark(effects: StreamlineEffects.quiet),
  home: const Home(),
)
```

`example/lib/presets/streamline_presets.dart` builds four presets from the look's settings, as code to copy: Vivid, Quiet,
Plain and Brushed (grey satin panels, small corners and one signal colour).

## One part, one kind, the whole app

Every part takes a `StreamlineStyle`: the catalin it is cast in, its enamel or its dial, its words, corners, padding,
least size, and its own light. The nearest one wins, field by field: the part's own `style`, then its kind's on the
theme (`cardStyle`, `textFieldStyle`, `chipStyle`, …), then Streamline's drawing. Each part's `style` lists what it
follows.

```dart
// This button.
StreamlineButton.chrome(
  style: StreamlineFinish.brushed.asStyle(),
  onPressed: open,
  child: const Text('Open'),
)

// Every plain button.
StreamlineThemeData.light().copyWith(
  buttonStyle: const StreamlineStyle(
    borderRadius: WidgetStatePropertyAll(BorderRadius.all(Radius.circular(8))),
  ),
)

// Every switch, lit in teal.
StreamlineThemeData.light().copyWith(
  switchStyle: const StreamlineStyle(
    backgroundColor: WidgetStatePropertyAll(Color(0xFF1F6F5C)),
  ),
)
```

What you put in a part (a card's content, a dialog's keys, a row's switch) keeps the app's own theme; plain words take the
part's ink.

The `asStyle()` of a `StreamlineFinish` sets how a part's chrome is polished, that of a `StreamlineEffects` all of its
light. On catalin of your own the legend takes the palette's ink or page, whichever reads, and so do the words on a plate
or a field of your own that the theme's don't read on; give a `foregroundColor` to choose them yourself.

`StreamlineColors.chrome` is the metal itself: `copyWith(chrome: const Color(0xFFB87333))` on a palette casts every bezel
and chrome key in copper.

`density` makes the controls lower and narrower (`StreamlineDensity.compact` takes 8 from a height), `motion` sets how
fast a key goes down and springs back, and `StreamlineTextTheme.from` takes a typeface of your own:

```dart
const colors = StreamlineColors.light();

StreamlineThemeData(
  colors: colors,
  textTheme: StreamlineTextTheme.from(colors, fontFamily: 'Futura'),
  density: StreamlineDensity.compact,
  motion: const StreamlineMotion(release: Duration(milliseconds: 420)),
)
```

## Surfaces

On the page a part stands in a chrome bezel of its own; on a card, a dialog or a bar it sits in a seat cut in the
enamel. The surface tells its parts: `StreamlineSeat.maybeOf(context)` gives whether they stand in seats (`seated`),
null on the page. Sitting in the seat is a choice, `StreamlineMerge`: `separate` keeps a part's own bezel on any
surface. Choose it for a subtree or one part (`StreamlineMergeScope`), or by kind of part in the theme. An app's own
enamel container wraps its content in a `StreamlineSeat`, and the parts inside sit in seats as on a card:

```dart
StreamlineThemeData.light().copyWith(
  merges: const StreamlineMerges(byKind: {StreamlineButton: StreamlineMerge.separate}),
);

StreamlineSeat(child: StreamlineSlider(value: 0.4, onChanged: (v) {}))
```

## A part of your own

A `StreamlinePaint` is a `CustomPaint` whose painter draws with what Streamline's own parts are drawn with. Its
`StreamlineCanvas` has boxes, circles and lines, in a colour or a gradient, the shadow a box casts and the shade inside
one:

```dart
class LampPainter extends CustomPainter {
  const LampPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final lamp = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.shortestSide / 2),
    );
    StreamlineCanvas(canvas)
      ..shadow(lamp, BoxShadow(color: color, blurRadius: 8))
      ..box(
        lamp,
        gradient: RadialGradient(
          colors: [Color.lerp(color, const Color(0xFFFFFFFF), .5)!, color],
        ),
      );
  }

  @override
  bool shouldRepaint(LampPainter old) => old.color != color;
}
```

```dart
StreamlinePaint(
  size: const Size.square(16),
  painter: LampPainter(StreamlineTheme.of(context).colors.lamp),
)
```

On the web a browser builds a program for every kind of gradient, shadow and clip as it first meets it, and the page
stands still for each, a tenth of a second or more on a phone. All of this is one program, which Streamline's own parts
have built already. Words and free paths go on the `Canvas` itself, in the same painter.

## Your own palette

Streamline ships one palette in light mode and one in dark mode. Build your own from a few colours; the rest follow:

```dart
StreamlineApp(
  theme: StreamlineThemeData.from(
    brightness: Brightness.light,
    accent: const Color(0xFF1F5E7A),
  ),
  darkTheme: StreamlineThemeData.from(
    brightness: Brightness.dark,
    accent: const Color(0xFFE0A84A),
  ),
  home: const Home(),
)
```

`enamel`, `page` and `ink` can be given too. The words on the accent take the darker or the lighter of `ink` and
`page`, whichever reads better.

## Tap targets

A finger's tap reaches 36 by 36 at the least, the height of Streamline's small button and its chips, and a pointer's 24
by 24 (`StreamlineTheme.tapTargets`). A control drawn smaller (a chip's or a tag's delete key, a carousel's lamp) takes
a tap over that much round its face; the rest keep their drawn size and spacing. For a platform's guideline put
ui_core's `RawTapTargetScope` round the app, and Streamline keeps it:

```dart
RawTapTargetScope(
  targets: RawTapTargets.material, // 48 for a finger; RawTapTargets.cupertino is 44
  child: StreamlineApp(theme: StreamlineThemeData.light(), home: const Today()),
)
```

## What's inside

| Group | Parts |
|---|---|
| App and navigation | app, scaffold, app bar, navigation bar, navigation rail, tab bar, breadcrumb, pagination, page dots, menu bar, toolbar, split view, page route, step progress |
| Actions | button, icon button, floating action button, button group, split button, toggle group, segmented control, link, chip, keyboard key |
| Text and value input | text field, password field, search field, number field, one-time code field, input group, tag input, combobox, select, multi-select, slider, range slider, dial picker, ruler picker, wheel picker, colour picker, rating, file upload |
| Choices | checkbox, checkbox group, radio, radio group, switch |
| Dates and times | calendar, date picker, date range picker, time picker, date and time picker, date field, time field |
| Lists and data | list tile, list group, section header, reorderable list, swipe actions, table, data table, timeline, tree, description list, accordion, disclosure, animated rows, followed list, code block, sound bars |
| Containers | card, media, carousel, scroll area, divider, avatar, avatar group, badge, tag, stat, readout |
| Overlays | dialog, sheet, side sheet, action sheet, menu, context menu, popover, hover card, tooltip, command palette, tour |
| Feedback | chat bubble, toast, banner, progress bar, spinner, skeleton, meter, refresh indicator, status view, work mark, swap, counter, arriving text |
| Charts | line, area, bar, scatter and donut charts, heatmap, gauge, sparkline |

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.18.0.

## Licence

BSD 3-Clause. The typefaces (SIL Open Font License 1.1) carry their own licence; see
[THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
