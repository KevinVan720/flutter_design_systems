# northern_lights_ui

Flutter controls in neutral greys with coloured light at their edges. The light follows the pointer, spreads along the
edge under a press, and rises from the lower edge of what is chosen, running or in use. The rest of the page stays grey.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/northern_lights_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Northern Lights on a 1024 × 768 desktop in dark mode: a dark grey page where only the running timer is lit, in colours along its lower edge.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/northern_lights_ui/screenshots/phone_dark.webp" width="26%" alt="Northern Lights on a 402 × 874 phone in dark mode: projects on dark cards, coloured light rising under those that are being worked on.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/northern_lights_ui/screenshots/desktop_light.webp" width="71.9%" alt="Northern Lights on a 1024 × 768 desktop in light mode: a board of tasks where only what is being worked on has coloured light at its lower edge.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/northern_lights_ui/screenshots/phone_light.webp" width="26%" alt="Northern Lights on a 402 × 874 phone in light mode: the running timer on a white card, coloured light rising from its lower edge.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=northern_lights) · [API
reference](https://pub.dev/documentation/northern_lights_ui/latest/)

## Install

```sh
flutter pub add northern_lights_ui
```

The typefaces come with the package: Albert Sans, to which figures of one width were added, and Geist Mono for code.

The package carries a skill that tells a coding agent which part to use and what makes a screen look like Northern
Lights: `dart run skills@ get --skill northern-lights-ui-screens` puts it in your app. In an app with no folder of your
agent yet, add `--agent claude`, `cursor`, `codex` or another the command lists.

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

Six sets of colours come with the package (`AuroraLights.boreal`, `storm`, `dusk`, `fjord`, `heather` and `moon`);
`AuroraLights` takes your own.

## Pages

`AuroraApp` is the whole app, and `AuroraApp.router` takes a router. `AuroraScaffold` puts the app's places in a bar at
a phone's foot, in a rail or in a sidebar, by the window's width; `AuroraScaffold.branches` keeps a navigator for each
of them. A page opens with `AuroraPageRoute`, or as an `AuroraPage` in a router's list, and on iOS a swipe from the
edge closes it.

In an app that stands on another app widget, one `AuroraHost` goes round every page:

```dart
CupertinoApp(
  localizationsDelegates: RawWidgetsLocalizations.delegates,
  builder: (context, page) => AuroraHost(child: page!),
  home: const Today(),
)
```

## Using it well

- Give a page one `AuroraButton.primary` or `AuroraIconButton.primary`, for what the page is for: it is lit at rest, and
  a second one beside it takes the eye off both.
- Mark a panel `running` only while something runs in it. Its colours drift, and they rest when it is out of sight.

## Without a pointer

- Every part is used from the keyboard, and a line of light on its edge shows where the focus is.
- A screen reader hears each control by its own name, also one that stands in a row or on a card. A button with only an
  icon needs a `semanticLabel`.
- Under a right-to-left `Directionality` every part mirrors. The parts speak ui_core's languages; an app adds its own
  words in `localizationsDelegates`.
- Text up to 200 % makes a control taller; it does not cut its words.
- With Reduce Motion the light stands still and pages fade in place.

## Tap targets

A finger's tap reaches 44 by 44, and the controls are drawn that tall for it; for a pointer they are 38 tall. What is
drawn smaller (a checkbox, a page's dot, a field's button) takes a tap over that much round it. For a platform's own
guideline put ui_core's `RawTapTargetScope` round the app, and the parts keep to it.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, host, scaffold, page route, app bar, navigation bar, navigation rail, tab bar, breadcrumb, pagination, step progress, page dots, menu bar, toolbar |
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

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.18.0.

## Licence

BSD 3-Clause. The typefaces (SIL Open Font License 1.1) carry their own licences; see
[THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
