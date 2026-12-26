# northern_lights_ui

Flutter controls in neutral greys with coloured light at their edges. The light follows the pointer, spreads along the
edge under a press, and rises from the lower edge of what is chosen, running or in use. The rest of the page stays grey.

## Install

```sh
flutter pub add northern_lights_ui
```

The typefaces come with the package: Albert Sans, to which figures of one width were added, and Geist Mono for code.

## A first app

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    title: 'Hello',
    theme: AuroraThemeData.light(),
    darkTheme: AuroraThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: AuroraButton.primary(
          onPressed: () => showAuroraToast(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## Turning the light down

`AuroraEffects` holds the light's levers: how much of it there is, how far it reaches in from the edge, how high it
rises, how it falls off, how fast it drifts, and the curtain over a running panel. The same object goes in three
places, and the nearest one wins, value by value:

```dart
// The whole app.
AuroraThemeData.dark(effects: AuroraEffects.quiet)

// One kind of part.
AuroraThemeData.dark(switchStyle: AuroraEffects.plain.asStyle())

// One part.
AuroraButton.primary(
  style: const AuroraEffects(light: 0.5, rise: 0.7).asStyle(),
  onPressed: save,
  child: const Text('Save'),
)
```

`quiet` is about half the light, `line` keeps only the bright line on the edge, and `plain` has none. Without light
every state still reads: what is chosen has a brighter face, the main action a solid one, and what is wrong keeps its
red. People who ask their system for more contrast get those forms whatever the app sets.

Four sets of colours come with the package (`AuroraLights.boreal`, `storm`, `dusk` and `moon`); `AuroraLights` takes
your own.

## Using it well

- Give a page one `AuroraButton.primary` or `AuroraIconButton.primary`, for what the page is for: it is lit at rest, and
  a second one beside it takes the eye off both.
- Mark a panel `running` only while something runs in it. Its colours drift, and they rest when it is out of sight.

## Tap targets

A finger's tap reaches 44 by 44, and the controls are drawn that tall for it; for a pointer they are 38 tall. What is
drawn smaller (a checkbox, a page's dot, a field's button) takes a tap over that much round it. For a platform's own
guideline put ui_core's `RawTapTargetScope` round the app, and the parts keep to it.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, scaffold, page route, app bar, navigation bar, navigation rail, tab bar, breadcrumb, pagination, step progress, page dots, menu bar, toolbar |
| Actions | button, icon button, floating action button, button group, toggle group, split button, link |
| Forms | text field, search, password, number, one-time code and tag fields, select, combobox, checkbox, checkbox group, radio group, switch, slider, range slider, rating, segmented button, chip, file upload, colour picker, dial, wheel and ruler pickers |
| Dates and times | calendar, date field, time field, and pickers for a date, a range of dates, and a date with its time |
| Lists and data | card, list tile, list group, section header, disclosure, accordion, table, data table, description list, reorderable list, swipe actions, refresh indicator, tree, timeline, chat bubble |
| Containers | scroll area, split view, carousel, media, avatar, avatar group, tag, divider, keyboard key |
| Overlays | dialog, sheet, side sheet, action sheet, popover, hover card, tooltip, tour, menu, context menu, command palette, toast |
| Feedback | banner, badge, status view, progress bar, spinner, skeleton, meter |
| Chats and work | arriving text, code block, sound bars, work mark, follow end, animated rows, counter, swap |
| Charts | line chart, bar chart, area chart, scatter chart, donut chart, heatmap, gauge, sparkline, stat |

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.12.0.

## Licence

BSD 3-Clause. The typeface (SIL Open Font License 1.1) carries its own licence; see
[THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
