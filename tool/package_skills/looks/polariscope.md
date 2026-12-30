---
look: polariscope
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the polariscope_ui package, the Polariscope design system: which part to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on polariscope_ui or imports
  package:polariscope_ui/polariscope_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  PolariscopeTextTheme: theme.textTheme.body
  PolariscopeColors: theme.colors.textMuted
  PolariscopeTone: PolariscopeTone.success
  PolariscopeIcons: PolariscopeIcon(PolariscopeIcons.plus)
---

## Intro

Polariscope is controls moulded in clear plastic and seen between two polarisers: stress in the plastic shows as bands of
colour, at rest already, and a touch bends them. Words stay solid on the clear middle of each piece.

## Set up

```sh
flutter pub add polariscope_ui
```

```dart
import 'dart:math' as math;

import 'package:polariscope_ui/polariscope_ui.dart';

void main() => runApp(
  PolariscopeApp(
    title: 'Radio',
    debugShowCheckedModeBanner: false,
    theme: PolariscopeThemeData.light(),
    darkTheme: PolariscopeThemeData.dark(),
    home: const RadioPage(),
  ),
);
```

`PolariscopeApp` is the whole app: light and dark after the device, the lit ground, page motion, toasts, the words of every
part. Put no other app widget around it. A brand's colour is dyed into the plastic:
`PolariscopeThemeData.light(dye: PolariscopeDye(…))` and the same for `PolariscopeThemeData.dark`. How much colour
the plastic shows is `effects:` on both themes: `PolariscopeEffects.standard` by itself, `PolariscopeEffects.vivid` for more,
`PolariscopeEffects.quiet` for less.

Icons are `PolariscopeIcon(PolariscopeIcons.play)`.

## A page

```dart
/// A page of the app: its bar and its scrolling body on one margin.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.maxWidth = 1200,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;

  /// 1200 for a page of several parts, 760 for a form, settings or one list.
  final double maxWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final side = math.max(20.0, (box.maxWidth - maxWidth) / 2);
      return Column(
        children: [
          Padding(
            // The bar has 20 of its own.
            padding: EdgeInsets.symmetric(horizontal: side - 20),
            child: PolariscopeAppBar(title: Text(title), actions: actions),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: side, vertical: 20),
              child: body,
            ),
          ),
        ],
      );
    },
  );
}

class RadioPage extends StatefulWidget {
  const RadioPage({super.key});

  @override
  State<RadioPage> createState() => _RadioPageState();
}

class _RadioPageState extends State<RadioPage> {
  static const stations = [
    ('Harbour', 'Slow music, no news'),
    ('Radio Nord', 'Talk until ten, then jazz'),
    ('Long Wave', 'Old records'),
  ];

  String station = 'Harbour';
  bool playing = true;
  double volume = .6;

  Future<void> _sleep() async {
    final sure = await showPolariscopeDialog<bool>(
      context: context,
      builder: (context) => PolariscopeDialog(
        title: const Text('Stop in an hour?'),
        content: const Text('The music fades out by itself.'),
        actions: [
          PolariscopeButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          PolariscopeButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Stop then'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    showPolariscopeToast(context, const Text('It stops in an hour'));
  }

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final now = PolariscopeCard(
      bands: PolariscopeBands.rich,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            playing ? 'Playing now' : 'Paused',
            style: theme.textTheme.small.copyWith(color: theme.colors.inkSoft),
          ),
          Text(station, style: theme.textTheme.display),
          PolariscopeSlider(
            semanticLabel: 'Volume',
            value: volume,
            onChanged: (next) => setState(() => volume = next),
          ),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: PolariscopeButton.primary(
                  icon: PolariscopeIcon(
                    playing ? PolariscopeIcons.pause : PolariscopeIcons.play,
                  ),
                  onPressed: () => setState(() => playing = !playing),
                  child: Text(playing ? 'Pause' : 'Play'),
                ),
              ),
              Expanded(
                child: PolariscopeButton(
                  icon: const PolariscopeIcon(PolariscopeIcons.timer),
                  onPressed: _sleep,
                  child: const Text('Sleep'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final list = PolariscopeListGroup(
      header: 'Stations',
      children: [
        for (final (name, note) in stations)
          PolariscopeListTile(
            title: Text(name),
            subtitle: Text(note),
            trailing: name == station
                ? const PolariscopeIcon(PolariscopeIcons.check)
                : null,
            onTap: () => setState(() => station = name),
          ),
      ],
    );
    final week = PolariscopeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('Hours this week', style: theme.textTheme.heading),
          const PolariscopeBarChart(
            height: 160,
            semanticLabel: 'Hours of radio on each day of this week',
            categories: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
            series: [
              PolariscopeChartSeries(
                label: 'Hours',
                points: [
                  PolariscopeChartPoint(0, 2),
                  PolariscopeChartPoint(1, 3),
                  PolariscopeChartPoint(2, 1),
                  PolariscopeChartPoint(3, 4),
                  PolariscopeChartPoint(4, 2),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    return AppPage(
      title: 'Radio',
      body: MediaQuery.sizeOf(context).width >= 1024
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20,
                    children: [now, week],
                  ),
                ),
                Expanded(child: list),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [now, list, week],
            ),
    );
  }
}
```

- Keep `AppPage` for every page of the app: the bar and the body stand on one margin at every width, and the bar keeps
  clear of the clock. A page without `PolariscopeScaffold` round it ends in a `SafeArea` with `top: false`, clear of the
  home bar.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- The act stands by what it acts on, as in the card above, or at the end of `PolariscopeAppBar`, in `actions:`. A form has
  its Save under the last field.
- Two to five main places: `PolariscopeScaffold.branches` with a page for each. It is a bar on a phone, a rail from 600 and
  a sidebar from 1024.
- Another page: `Navigator.of(context).push(PolariscopePageRoute<void>(builder: (context) => const RadioPage()))`. The bar
  shows its way back by itself.
- A form is checked when it is sent, not while someone types: the button looks at the answers and gives
  `PolariscopeTextField` its `errorText:`; the next edit takes it away.

## Choices

| A page of settings | `PolariscopeListGroup` for each subject, a `PolariscopeListTile` for each setting with a `PolariscopeSwitch` as `trailing:` | a `PolariscopeCard` for each setting |
| Fields of a form | `PolariscopeTextField` with its `labelText:`; any other control under a label in a `PolariscopeField` | a `Text` over a control |
| The one thing a page is about | `PolariscopeCard(bands: PolariscopeBands.rich)` | a picture or a coloured panel behind it |
| An accent of the app's own | `dye:` on `PolariscopeThemeData.light` and `PolariscopeThemeData.dark` | a colour on each button |

## Rules

Each rule has a way to check it.

1. **The plastic carries the colour, nothing else does.** Bands come from the parts. A state has a `PolariscopeTone` on a
   `PolariscopeTag` or a `PolariscopeBanner`, with a word. *Check: no `Color(0x`, no `Gradient`, no coloured icon.*
2. **One rich piece.** `PolariscopeBands.rich` belongs to the one card the page is about; every other keeps the bands it has
   by itself. *Check: at most one can be seen at a time.*
3. **One printed key.** `PolariscopeButton.primary` is the page's one act. Every other is `PolariscopeButton`, or
   `PolariscopeButton.text` for the least. Keys side by side have one height and their words on one line. *Check: at most one
   can be seen; an open dialog counts as a page of its own.*
4. **Words on the clear middle.** A piece is clear where its words are: give it room, and set no words over a band.
   *Check: no `Text` closer than 16 to a card's edge, no small text on a `PolariscopeBands.rich` card's rim.*
5. **One sheet.** What lies in a `PolariscopeCard` shows that card's bands, running on through it. No card stands in a
   card, and a `PolariscopeListGroup` is a piece already. *Check: follow each card down.*
6. **A touch answers with light.** Hover, press and drag bend the bands by themselves. *Check: no scale, no lift, no ripple
   and no glow of your own.*
7. **Text styles by role.** `theme.textTheme.display` for the one large word or figure, `theme.textTheme.heading` for a
   card's name, `theme.textTheme.body` to read, `theme.textTheme.small` for a note. Quieter words take
   `theme.colors.inkSoft`. *Check: no `TextStyle(`.*
8. **Its own distances.** 20 between pieces and round the page, 24 between two columns, 16 in a card, 12 between keys side by
   side. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
9. **A width for reading.** `AppPage` holds a page of several parts to 1200, and with 760 a form, settings or one list.
   *Check at 1440: no field is wider than 760, and no page of several parts is one narrow column beside an empty half.*

## Never

- No photo or pattern behind the plastic: the ground is the light it is seen by.
- No `BackdropFilter`: this is clear plastic, not frosted glass.
- No bands that move by themselves on a page people read.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

PolariscopeTheme.of(context)

## App in the test

## More parts

### Page
- PolariscopeApp: The app itself: the look in light and dark mode, page motion, toasts.
- PolariscopePageRoute: Pushes a page.
- PolariscopeDestination: One place of the app shell.

### Plastic
- PolariscopeBands: How much colour a piece holds at rest, for one card or for the whole app.
- PolariscopeEffects: How strongly the material shows, also under a press.
- PolariscopeDye: A colour the clear plastic is dyed in, for an accent of your own.
- PolariscopeMergeScope: Makes the parts in a card pieces of their own.
- PolariscopeIcon: An icon in thin even strokes.

### Rows and forms
- PolariscopeField: Any control with its label over it and its help or error under it.
- PolariscopeDateField: A day typed in a form.
- PolariscopeHoldToConfirm: A key that is loaded further while it is held, for what can't be undone.

### Over the page
- showPolariscopeDialog: Opens a dialog and waits for its answer.
- PolariscopeSheet: The plate of a bottom sheet: a grip, a title, its content.
- PolariscopeSideSheet: The plate of a side sheet.
- PolariscopeContextMenu: Commands on a right click or a long press.
