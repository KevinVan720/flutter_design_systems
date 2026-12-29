---
look: backlit
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the backlit_ui package, the Backlit design system: panels with a lamp
  behind them and fields that are lit openings in a dark wall. Which part to use for what, its exact names and
  parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use
  it whenever a Flutter app depends on backlit_ui or imports package:backlit_ui/backlit_ui.dart and any screen, form,
  list, settings page, player, timer, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
lists:
  BacklitTextTheme: theme.textTheme.secondary
  BacklitColors: theme.colors.inkMuted
  BacklitLamps: BacklitLamps.reef
  BacklitTone: BacklitTone.success
  BacklitIcons: BacklitIcon(BacklitIcons.play)
fontLoader: backlitLoadFonts
---

## Intro

Backlit is a plain wall with lamps behind it. What is pressed stands a little in front of the wall, and its light falls on
the wall round it; what is filled in (a field, a slider, a bar of a chart) is an opening with light inside. Most of a page
stays dark, so the light says what matters now.

## Set up

```sh
flutter pub add backlit_ui
```

```dart
import 'package:backlit_ui/backlit_ui.dart';

void main() => runApp(
  const BacklitApp(
    title: 'Practice',
    debugShowCheckedModeBanner: false,
    home: PracticePage(),
  ),
);
```

`BacklitApp` is the whole app: light and dark after the device, the wall behind every page, page motion, toasts, the words
of every part. Put no other app widget around it. The light has two colours, one above and one below. For another pair give
`BacklitThemeData.light(lamps: BacklitLamps.reef)` as `theme:` and the same with `BacklitThemeData.dark` as
`darkTheme:`, or `const BacklitLamps(upper: …, lower: …)` for two colours of your own. How much light the
whole app has is `effects:` of `BacklitApp`: `BacklitEffects.full` as Backlit is drawn, `BacklitEffects.quiet` with less,
`BacklitEffects.plain` with none.

Icons are `BacklitIcon(BacklitIcons.play)`. For one it lacks use an icon package with thin lines.

## A page

```dart
class PracticePage extends StatefulWidget {
  const PracticePage({super.key});

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  int place = 0;
  bool running = true;
  String next = 'Scales in thirds';

  void _choose(String piece) {
    setState(() => next = piece);
    showBacklitToast(context, Text('$piece comes next'));
  }

  @override
  Widget build(BuildContext context) {
    final text = BacklitTheme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    Widget column(Widget child) => Align(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200 + 2 * 22),
        child: child,
      ),
    );
    final now = BacklitCard(
      running: running,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text('Nocturne in E flat', style: text.title),
              Text(
                running ? 'Since 14:05' : 'Stopped at 14:29',
                style: text.secondary,
              ),
            ],
          ),
          Text('24:10', style: text.display),
          const BacklitProgressBar(
            value: 24 / 45,
            semanticLabel: '24 of 45 minutes',
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: BacklitButton.primary(
              icon: BacklitIcon(running ? BacklitIcons.stop : BacklitIcons.play),
              onPressed: () => setState(() => running = !running),
              child: Text(running ? 'Stop' : 'Go on'),
            ),
          ),
        ],
      ),
    );
    final week = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        const BacklitSectionHeader(title: Text('Minutes this week')),
        BacklitBarChart(
          semanticLabel: 'Minutes this week',
          height: 180,
          categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
          highlighted: const BacklitChartPointRef(0, 4),
          series: [
            BacklitChartSeries(
              label: 'Minutes',
              points: [
                for (final (i, y) in const [35.0, 50.0, 20.0, 45.0, 24.0].indexed)
                  BacklitChartPoint(i.toDouble(), y),
              ],
            ),
          ],
        ),
      ],
    );
    final pieces = BacklitListGroup(
      header: const Text('What comes next'),
      children: [
        for (final (piece, minutes) in const [
          ('Scales in thirds', '10 min'),
          ('Gymnopédie No. 1', '15 min'),
          ('Sight reading', '10 min'),
        ])
          BacklitListTile(
            title: Text(piece),
            trailing: Text(piece == next ? 'Next, $minutes' : minutes),
            onTap: () => _choose(piece),
          ),
      ],
    );
    return BacklitScaffold(
      header: const Text('Practice'),
      selectedIndex: place,
      onDestinationSelected: (to) => setState(() => place = to),
      destinations: const [
        BacklitDestination(icon: BacklitIcon(BacklitIcons.timer), label: 'Now'),
        BacklitDestination(icon: BacklitIcon(BacklitIcons.chart), label: 'Weeks'),
        BacklitDestination(
          icon: BacklitIcon(BacklitIcons.settings),
          label: 'Settings',
        ),
      ],
      body: Column(
        children: [
          column(const BacklitAppBar(title: Text('Now'))),
          Expanded(
            child: SingleChildScrollView(
              child: SafeArea(
                top: false,
                child: column(
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 48,
                          children: [
                            Expanded(child: now),
                            Expanded(
                              child: Column(
                                spacing: 48,
                                children: [week, pieces],
                              ),
                            ),
                          ],
                        )
                      : Column(spacing: 40, children: [now, week, pieces]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- `BacklitScaffold` is the app's frame: its places are a floating bar on a phone, icons down the side from 600 wide and a
  column with names from 1024. It draws no page margins and does not scroll: each page is a `BacklitAppBar` over a scroll
  view, both in one column at most 1200 wide.
- `BacklitAppBar` starts its title 22 from its edge. Give the page the same 22 and the same column, so that the title
  stands over the cards at every width.
- On a phone the page goes on under the floating bar. A `SafeArea(top: false)` inside the scroll view keeps its end clear
  of it.
- The page's main act is a `BacklitButton.primary` where the thing it acts on stands, mostly in the one `BacklitCard`; a
  form has it under its last field.
- Another page: `Navigator.of(context).push(BacklitPageRoute<void>(builder: (context) => const PracticePage()))`. Its
  `BacklitAppBar` shows the way back by itself.

## Choices

| The one thing on a page that stands apart (what plays, what runs, the next step) | `BacklitCard`, with `running: true` while it goes on | a `BacklitCard` for every section |
| One subject with its own content and acts | the wall itself, under a `BacklitSectionHeader`; `BacklitCard` for the first of them alone | a `BacklitCard` in a `BacklitCard` |
| Items of one kind, one under the other | `BacklitListGroup` with `BacklitListTile`s: one quiet panel without a lamp, its name in `header:` | a `BacklitCard` for each item |
| Values of a week or of a few things, one of them now | `BacklitBarChart` with `highlighted:` on the one that counts now | `BacklitLineChart` |
| An amount that is felt more than typed (volume, light) | `BacklitSlider`: it fills with light | `BacklitNumberField` |
| A setting with its switch | `BacklitSwitch` with its words as `label:` | `BacklitSwitch` set beside a text by hand |
| A figure that is read from across the room (a running clock) | a `Text` in `theme.textTheme.display`; `BacklitCounter` when it changes while it is read | `BacklitStat` |
| Fields of a form | a `Column` with 24 between them; `BacklitTextField` checks its text in Flutter's `Form`, `BacklitField` goes round a control without a name | labels written by hand |
| How something stands (done, late) | `BacklitTag` with a `tone:`; `active: true` while it goes on | a light behind the row |
| An answer that is needed before going on (delete, discard) | `showBacklitDialog` with a `BacklitDialog`; `isDestructiveAction: true` on its `BacklitButton.primary` where something is lost | `showBacklitBottomSheet`, `showBacklitToast` |

## Rules

Each rule has a way to check it.

1. **Light means now.** What is lit is what runs, what is chosen, or what to press next. Everything else is as dark as the
   wall. *Check: count what glows on the page, the open place in the navigation left out. Three is plenty; name for each
   what it says.*
2. **One lamp for the page's act.** `BacklitButton.primary` stands once on a page. The others are `BacklitButton` or
   `BacklitButton.text`. An open dialog or sheet counts as a page.
   *Check: at most one `BacklitButton.primary` can be seen at a time.*
3. **Side by side alike.** Buttons side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no button of a pair breaks into two lines.*
4. **Room for the light.** At least 12 stay free round a part that glows, 24 between the parts of a card, 40 or more
   between sections. *Check: no light falls on the words of something else.*
5. **A plain wall.** The page is one colour. Behind parts that glow lies no picture, no gradient and no coloured box. A
   panel of your own that holds such parts is a `BacklitWall` with `color: theme.colors.panel`.
   *Check: no `ColoredBox`, `DecoratedBox` or `Container` with a colour on any page.*
6. **Sections on the wall.** A section is a `BacklitSectionHeader` and what belongs to it, with no box round it. Rows
   alone stand on a panel, that of their `BacklitListGroup`.
   *Check: at most one `BacklitCard` to a page, or a row of equal ones where each is one thing (a project, a room).*
7. **No colour but the light's.** Icons and words are `theme.colors.ink` and `theme.colors.inkMuted`. Red and green say
   wrong and done, through `tone:` on `BacklitTag` and `BacklitBanner`. *Check: no icon and no title is coloured for its looks.*
8. **Large and quiet type.** `theme.textTheme.title` for the card's name, `theme.textTheme.heading` for a section (the
   `BacklitSectionHeader` sets it), `theme.textTheme.secondary` for a second line. One `theme.textTheme.display` to a page.
   *Check: no `TextStyle`, and few words: a page full of text belongs in another look.*
9. **It works without light.** People who ask for more contrast see the page with none. A state is said in words or by its
   part as well. *Check: with `BacklitApp(effects: BacklitEffects.plain)` one can still tell what runs and what is chosen.*

## Never

- No shadow and no glow of your own: a `BoxShadow` is not this light. `BacklitCard` and the buttons bring theirs.
- No line round a section, no capitals for labels.
- No third colour of light on a page. `BacklitLamps.danger` and `BacklitLamps.success` come with the parts that say so.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

BacklitTheme.of(context)

## App in the test

## More parts

### Page
- BacklitApp: The app itself: theme, dark theme, how much light, toasts, page motion.
- BacklitPageRoute: Pushes a page.
- BacklitWall: What light falls on: round parts that glow, on a panel of your own.
- BacklitIcon: Draws an icon of BacklitIcons.

### Forms
- BacklitField: A name and a line of help round a control that has none of its own.
- BacklitDateField: A day that is typed.
- BacklitHoldToConfirm: A button that has to be held, for a step that should not happen by accident.

### Over the page
- BacklitDialog: A question or a small form, shown with showBacklitDialog.
- BacklitContextMenu: Commands on a right click or a long press.
