# hyper_ui

Flutter controls in white groups on pale grey, with one blue for what is on and large, quiet titles that shrink into
the bar. A card sinks and tilts under a finger, a pill carries what is chosen, and dialogs rise from a phone's foot.

The look follows Xiaomi's HyperOS as closely as public material allows. The package is independent: it is neither made
nor endorsed by Xiaomi, and has none of its artwork, icons or typefaces.

## Install

```sh
flutter pub add hyper_ui
```

## A first app

```dart
import 'package:hyper_ui/hyper_ui.dart';

void main() => runApp(
  HyperApp(
    title: 'Hello',
    home: CustomScrollView(
      slivers: [
        const HyperSliverAppBar(title: Text('Today')),
        SliverPadding(
          padding: const EdgeInsets.all(12),
          sliver: SliverToBoxAdapter(
            child: HyperCard(
              onTap: () {},
              child: const Text('Proof the studio map'),
            ),
          ),
        ),
      ],
    ),
  ),
);
```

`HyperApp` follows the system's light or dark look unless you give it a `brightness`.

## Making it yours

`HyperFeel` holds what you can turn: the accent, how round and how smooth the corners are, how a card gives way, how
much a press darkens and how deep the shadows are. The same object goes in three places, and the nearest one wins,
value by value:

```dart
// The whole app.
HyperThemeData.light(feel: const HyperFeel(accent: Color(0xFF12A05F)))

// One kind of part.
HyperThemeData.light(cardStyle: const HyperFeel(corners: 0.5).asStyle())

// One part.
HyperCard(
  style: const HyperFeel(give: HyperGive.sink).asStyle(),
  onTap: open,
  child: const Text('This week'),
)
```

The theme has three more settings: `bar` puts a phone's bar at its foot in place of floating (`HyperBarPlace.fixed`),
`density` brings the parts closer together, and `typeface` sets your own typeface.

## Components

| Group | Components |
|---|---|
| Shell and navigation | app, scaffold, page route, app bar with a large title, navigation bar, navigation rail, tab bar, breadcrumb, pagination, step progress, page dots, menu bar, toolbar |
| Actions | button, icon button, floating action button, button group, toggle group, split button, link |
| Forms | text field, search, password, number, one-time code and tag fields, select, combobox, checkbox, checkbox group, radio group, switch, slider, range slider, ruler, dial, rating, segmented button, chip, file upload, colour picker, wheels, and pickers for a date, a range of dates and a time |
| Lists and data | card, list tile, list group, section header, disclosure, accordion, table, data table, scroll area, split view, carousel, reorderable list, swipe actions, tree, timeline, chat bubble, avatar and more |
| Overlays | dialog, sheets, action sheet, popover, hover card, tooltip, tour, menu, context menu, command palette, toast |
| Feedback | banner, badge, status view, progress bar, spinner, skeleton, meter |
| Chats and work | arriving text, code block, sound bars, work mark, follow end, animated rows, counter, swap |
| Charts | line chart, bar chart, area chart, scatter chart, donut chart, heatmap, gauge, sparkline, stat |

`HyperScaffold` holds an app's places. On a phone they are a floating bar with the main action beside it. From 760
wide they are a list at the side, which can be put away; a small bar at the top takes its place then.

## Documentation

- [Hyper's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper/): when to use it and what can be turned.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/hyper_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. The typefaces, Reddit Sans and Geist Mono, come with the package under the SIL Open Font License 1.1, the
icons are from Lucide (ISC) and Phosphor (MIT); see [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).