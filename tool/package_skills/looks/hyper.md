---
look: hyper
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the hyper_design_ui package, a look after Xiaomi's HyperOS: white groups
  on pale grey, one blue for what is on, large quiet titles that shrink into the bar, and a floating bar. Which part to use
  for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on hyper_design_ui or imports
  package:hyper_design_ui/hyper_design_ui.dart and any screen, form, list, settings page, dialog, menu, chart, navigation or
  theme is to be made, changed or reviewed.
lists:
  HyperTextTheme: theme.textTheme.secondary
  HyperIcons: HyperIcon(HyperIcons.add)
  HyperTone: HyperTone.success
---

## Intro

This look is after HyperOS 4, the system on Xiaomi's phones: white groups on a pale ground, no lines between things, thin
large figures, and one blue for what is on. What floats is glass, and a button grows into its menu.

## Set up

```sh
flutter pub add hyper_design_ui
```

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() => runApp(
  const HyperApp(
    title: 'Sleep',
    debugShowCheckedModeBanner: false,
    home: SleepPage(),
  ),
);
```

`HyperApp` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no other app
widget around it; an app that has to keep its own puts `HyperHost` in its `builder:`. For a brand give it
`HyperThemeData.light(feel: const HyperFeel(accent: …))` as `theme:` and `HyperThemeData.dark` with the same `feel:` as `darkTheme:`: the accent takes the blue's place, the greys stay.

`HyperFeel` also holds `corners:`, `press:`, `lift:` and `glass:`: how round the corners are, how much a press darkens, how
deep the shadows of what floats are, and the glass. By `asStyle()` it goes to one kind of part in the theme or to one part
as the `style:` of a `HyperCard`.

Icons are `HyperIcon(HyperIcons.add)`: the outlined ones for places that are not open, the filled ones for the open place.

## A page

```dart
class SleepPage extends StatefulWidget {
  const SleepPage({super.key});

  @override
  State<SleepPage> createState() => _SleepPageState();
}

class _SleepPageState extends State<SleepPage> {
  int place = 0;
  bool alarm = true;
  bool quiet = true;
  String sound = 'Rain';

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final phone = width < 760;
    final wide = width >= 1024;
    final text = HyperTheme.of(context).textTheme;
    final night = HyperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Last night', style: text.secondary),
          Text('7 h 20 min', style: text.display),
          const SizedBox(height: 16),
          const HyperBarChart(
            semanticLabel: 'Hours slept this week',
            categories: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
            highlighted: HyperChartPointRef(0, 6),
            valueFormat: HyperChartValueFormat(suffix: ' h'),
            series: [
              HyperChartSeries(
                label: 'Slept',
                points: [
                  HyperChartPoint(0, 6.5),
                  HyperChartPoint(1, 7.1),
                  HyperChartPoint(2, 5.8),
                  HyperChartPoint(3, 7.6),
                  HyperChartPoint(4, 6.9),
                  HyperChartPoint(5, 8.4),
                  HyperChartPoint(6, 7.3),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    final tonight = HyperListGroup(
      children: [
        HyperListTile(
          title: const Text('Wake me at 6:45'),
          subtitle: const Text('In 8 hours'),
          trailing: HyperSwitch(
            value: alarm,
            onChanged: (on) => setState(() => alarm = on),
          ),
        ),
        HyperListTile(
          title: const Text('Keep calls silent'),
          subtitle: const Text('From ten until I get up'),
          trailing: HyperSwitch(
            value: quiet,
            onChanged: (on) => setState(() => quiet = on),
          ),
        ),
        HyperMenu(
          entries: [
            for (final name in const ['Rain', 'Sea', 'Nothing'])
              HyperMenuEntry(
                label: name,
                onPressed: () => setState(() => sound = name),
              ),
          ],
          builder: (context, anchor) => HyperListTile.choice(
            title: const Text('Fall asleep to'),
            value: Text(sound),
            onTap: anchor.toggle,
          ),
        ),
      ],
    );
    return HyperScaffold(
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      floatingAction: HyperFloatingActionButton(
        icon: const HyperIcon(HyperIcons.add),
        semanticLabel: 'New alarm',
        onPressed: () {},
      ),
      destinations: const [
        HyperDestination(icon: HyperIcon(HyperIcons.moon), label: 'Sleep'),
        HyperDestination(icon: HyperIcon(HyperIcons.clock), label: 'Alarms'),
      ],
      body: CustomScrollView(
        slivers: [
          HyperSliverAppBar(
            title: const Text('Sleep'),
            subtitle: const Text('Sunday, 6 December'),
            actions: [
              if (!phone)
                HyperIconButton.plain(
                  icon: const HyperIcon(HyperIcons.add),
                  semanticLabel: 'New alarm',
                  onPressed: () {},
                ),
              HyperIconButton.plain(
                icon: const HyperIcon(HyperIcons.more),
                semanticLabel: 'More',
                onPressed: () {},
              ),
            ],
          ),
          HyperSliverPage(
            sliver: SliverToBoxAdapter(
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        Expanded(child: night),
                        Expanded(child: tonight),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [night, tonight],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- `HyperScaffold` is the app's frame: its places stand in a bar that floats over a phone's foot, with `floatingAction:` beside
  it. From 760 wide they stand in a small bar at the head, from 1180 in a list at the side, and `floatingAction:` is not
  drawn: the same act goes in the page's bar, as above. `HyperScaffold.branches` takes a first page for each place in place
  of `body:`, and each place keeps the pages opened in it.
- Every page is a `CustomScrollView`: first a `HyperSliverAppBar`, whose large name shrinks into the bar, then one
  `HyperSliverPage` with all the rest. That keeps the margins, at most 1200 wide, and leaves room for what floats. A page
  that is one form takes `maxWidth: 760` on both. A long list is a `SliverList.builder` as its `sliver:`.
- A page that must not scroll has a `HyperAppBar` in a `Column`.
- Another page: `Navigator.of(context).push(HyperPageRoute<void>(builder: (context) => const SleepPage()))`. The way back comes
  by itself.

## Choices

| Items of one kind, one under the other | `HyperListTile`s in a `HyperListGroup`, without lines | a `HyperCard` for each item |
| A setting with its switch | `HyperListTile` with a `HyperSwitch` as `trailing:` | `HyperCheckbox` |
| A setting with a few answers | `HyperListTile.choice` in a `HyperMenu`: the answer stands in the row, the choice opens over it | a page of its own for three answers |
| A setting that opens a page | `HyperListTile` with `showChevron: true` | a button at the end of the row |
| Things to do with what is open | `HyperMenu` from a `HyperIconButton.plain` in the bar | a row of buttons under the title |
| The app's one act (new, write) | `HyperFloatingActionButton` as `floatingAction:` of `HyperScaffold` | `HyperButton.primary` at the head of a page |
| One value of a chart that counts | `highlighted:` of `HyperBarChart`: it is blue, the others grey | a colour for every column |
| The one figure of a page | `theme.textTheme.display` over its chart | `HyperGauge` and the figure once more |
| A weather page, a player, a picture that says where one is | `HyperScene` with a `HyperBackdrop`: all parts on it turn to glass by themselves | clear cards on a plain page |
| Fields of a form | Flutter's `Form` round a `Column` with 12 between them; `HyperField` round a control without a name | labels written by hand |
| An answer that is needed before going on (delete, discard) | `showHyperDialog` with a `HyperDialog`: from the foot of a phone, in the middle of a computer | `showHyperBottomSheet`, `showHyperToast` |

## Rules

Each rule has a way to check it.

1. **Groups, not lines.** What belongs together lies on one white `HyperListGroup` or `HyperCard`, and the pale ground is
   between them. Rows are kept apart by their height. *Check: no `HyperDivider` in a list, no edge round a card.*
2. **Blue is what is on.** A switch, the chosen value, the main act: `theme.colors.accent` by the parts themselves. Icons and
   titles are never blue. *Check: point at each blue thing and say what is on or done by it.*
3. **One main act.** The `HyperFloatingActionButton` of the app on a phone, or one `HyperButton.primary` at the foot of a
   page or a dialog; the button beside it is the grey `HyperButton`, as high and as wide.
   *Check: at most one blue button can be seen at a time.*
4. **A large quiet title.** The page's name goes in `HyperSliverAppBar` and shrinks as the page is read; the bar holds at most
   two `HyperIconButton.plain`. *Check: drag the page up; the name stands small in the bar.*
5. **Thin and large for one figure.** `theme.textTheme.display` once to a page, everything else
   `theme.textTheme.bodyStrong` for a row's first line and `theme.textTheme.secondary` for its second.
   *Check: no `TextStyle`, no second large figure.*
6. **Round, and softly.** Corners come from the parts and from `corners:` of `HyperFeel`. *Check: no `BorderRadius` in the
   code.*
7. **Glass only over something.** On a plain page only what floats is glass. Each button in the top bar is a pane of its
   own once the page has scrolled: one or two, no more. *Check: no `BackdropFilter` in the code, and a `HyperScene` only
   with a picture that says something.*
8. **Rows are for thumbs.** A row with an `onTap:` of `HyperListTile` is pressed as a whole. A `HyperSwitch` stands at the
   end of its row and needs no `semanticLabel:` there: the row's words name it. A name is one line.
   *Check at 360: no name in a row breaks into a third line.*
9. **Its own distances.** 12 between groups and 16 inside one; `HyperSliverPage` brings the margins. *Check: no other number in
   a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No shadow under a card: only what floats has one.
- No coloured cards and no coloured icons in a list of settings; the words lead.
- None of Xiaomi's names, pictures, icons or typefaces: the look is after their system, not theirs.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

HyperTheme.of(context)

## App in the test

## More parts

### Page
- HyperApp: The app itself: theme, dark theme, toasts, page motion.
- HyperSliverPage: What a page holds under its bar: the margins, the width, room for what floats.
- HyperPageRoute: Pushes a page.
- HyperPage: A page in a router's list.
- HyperHost: The look in a MaterialApp or another app widget, in its builder.
- HyperScene: A page on a picture; all parts on it are glass.
- HyperBackdrop: The picture and the deep colour of a HyperScene.
- HyperFeel: The accent, the corners, the press, the shadows and the glass, for the app or for one part.

### Forms
- HyperField: A name and a line of help round a control that has none of its own.
- HyperHoldToConfirm: A button that has to be held, for a step that should never happen by accident.

### Over the page
- showHyperDialog: Shows a dialog and gives back its answer.
- HyperDialog: The question, its words and its buttons.
