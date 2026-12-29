---
look: cyberdeck
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the cyberdeck_ui package, the Cyberpunk design system: flat boxes with
  cut corners, condensed capitals, one acid yellow and readings in figures of one width. Which part to use for what, its
  exact names and parameters, how a page is put together on a phone and a desktop, in dark and light, and a checklist to
  finish with. Use it whenever a Flutter app depends on cyberdeck_ui or imports package:cyberdeck_ui/cyberdeck_ui.dart and
  any screen, form, list, settings page, dashboard, dialog, menu, chart, navigation or theme is to be made, changed or
  reviewed.
lists:
  CyberdeckTextTheme: theme.textTheme.secondary
  CyberdeckColors: theme.colors.textMuted
  CyberdeckSpacing: CyberdeckSpacing.large
  CyberdeckTagTone: CyberdeckTagTone.success
width: >-
  On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760. The marks of the page
  fill both sides by themselves.
---

## Intro

Cyberpunk is the deck of a machine that somebody runs: flat boxes with their corners cut off, thin cyan lines, readings in
figures, and one block of yellow for what to do. It is dark first; its light side is the same deck on pale paper.

## Set up

```sh
flutter pub add cyberdeck_ui lucide_icons_flutter
```

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const CyberdeckApp(
    title: 'Fleet',
    debugShowCheckedModeBanner: false,
    home: FleetPage(),
  ),
);
```

`CyberdeckApp` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no
other app widget around it. An app that is dark only gets `brightness: Brightness.dark`. For a brand give it
`CyberdeckThemeData.from(brightness: Brightness.light, fill: …, line: …)` as `theme:` and the same with
`Brightness.dark` as `darkTheme:`: the fill takes the yellow's place, the line the cyan's.

`CyberdeckEffects` in the theme holds the marks on the page (grid, stripes, rulers): `CyberdeckEffects.full` as Cyberpunk is
drawn, `CyberdeckEffects.quiet` with fewer, `CyberdeckEffects.plain` with none.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class FleetPage extends StatefulWidget {
  const FleetPage({super.key});

  @override
  State<FleetPage> createState() => _FleetPageState();
}

class _FleetPageState extends State<FleetPage> {
  static const drones = [
    ('Heron', 'Harbour round', 82, true),
    ('Kite', 'Dock 3, charging', 34, false),
    ('Swift', 'North gate', 57, true),
  ];
  int place = 0;
  String show = 'all';
  bool called = false;

  Future<void> _callBack() async {
    final sure = await showCyberdeckDialog<bool>(
      context: context,
      builder: (context) => CyberdeckDialog(
        title: const Text('Call Heron back?'),
        content: const Text('It lands at dock 2 in four minutes.'),
        actions: [
          CyberdeckButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Let it fly'),
          ),
          CyberdeckButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Call back'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => called = true);
    showCyberdeckToast(context, const Text('Heron lands at 14:06'));
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final theme = CyberdeckTheme.of(context);
    final lead = CyberdeckCard(
      hero: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CyberdeckSpacing.regular,
        children: [
          Row(
            children: [
              Expanded(child: Text('Heron', style: theme.textTheme.title)),
              CyberdeckTag(
                label: Text(called ? 'Landing' : 'In the air'),
                tone: CyberdeckTagTone.info,
              ),
            ],
          ),
          const Center(
            child: CyberdeckGauge(
              value: 82,
              max: 100,
              label: 'Battery',
              valueFormat: RawChartValueFormat(suffix: ' %'),
            ),
          ),
          Text(
            'Harbour round, lap 3 of 5',
            style: theme.textTheme.body,
          ),
          CyberdeckButton.primary(
            icon: const Icon(LucideIcons.undo2),
            onPressed: called ? null : _callBack,
            child: const Text('Call back'),
          ),
        ],
      ),
    );
    final fleet = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CyberdeckSpacing.regular,
      children: [
        CyberdeckSegmentedButton<String>(
          value: show,
          onChanged: (next) => setState(() => show = next),
          segments: const [
            CyberdeckSegment(value: 'all', label: Text('All')),
            CyberdeckSegment(value: 'air', label: Text('In the air')),
            CyberdeckSegment(value: 'dock', label: Text('Docked')),
          ],
        ),
        CyberdeckDataFrame(
          children: [
            for (final (i, (name, where, charge, flies)) in drones.indexed)
              if (show == 'all' || flies == (show == 'air'))
                CyberdeckListTile(
                  index: Text('0${i + 1}'),
                  title: Text(name),
                  subtitle: Text(where),
                  trailing: Text('$charge %', style: theme.textTheme.mono),
                  onTap: () {},
                ),
          ],
        ),
      ],
    );
    return CyberdeckScaffold(
      header: const Text('Fleet'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        CyberdeckDestination(icon: Icon(LucideIcons.radar), label: Text('Now')),
        CyberdeckDestination(icon: Icon(LucideIcons.map), label: Text('Routes')),
        CyberdeckDestination(
          icon: Icon(LucideIcons.settings),
          label: Text('Setup'),
        ),
      ],
      body: CyberdeckScreen(
        maxWidth: 1200,
        topBar: const CyberdeckAppBar(title: Text('Now')),
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CyberdeckSpacing.large,
                children: [
                  Expanded(child: lead),
                  Expanded(child: fleet),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CyberdeckSpacing.large,
                children: [lead, fleet],
              ),
      ),
    );
  }
}
```

- `CyberdeckScaffold` is the app's frame: its places stand in a bar at a phone's foot, in a rail from 600 wide and in a side
  column from 1024. `CyberdeckScaffold.branches` keeps each place's own pages. One act that belongs to every place is the
  `action:` of `CyberdeckScaffold`.
- `CyberdeckScreen` is every page. Its body scrolls by itself, in the page's margins: put no `ListView` and no
  `Expanded` round it. Panels side by side take `maxWidth: 1200` on the `CyberdeckScreen`, a page that is one form 760.
  For a long list set `scroll: false` on it and give it a `ListView.builder`.
- A page with an act of its own (Save) has it as `footer:` of its `CyberdeckScreen`. On a phone it is as wide as the page:
  `SizedBox(width: phone ? double.infinity : null, child: …)`, with `phone` for a window under 600.
- Another page: `Navigator.of(context).push(CyberdeckPageRoute<void>(builder: (context) => const FleetPage()))`. Its
  `CyberdeckAppBar` takes `onBack: () => Navigator.of(context).pop()`.

## Choices

| Items of one kind, one under the other | `CyberdeckListTile` in a `CyberdeckDataFrame`; `index:` of the `CyberdeckListTile` where the order counts | a `CyberdeckCard` for each item |
| The one subject of the page | `CyberdeckCard(hero: true)`, one to a page | several of them |
| A reading that is watched | `CyberdeckGauge` in the `CyberdeckCard` it belongs to; `CyberdeckMeter` in a row or a small space | large text in a `CyberdeckCard` |
| A few facts about the whole page (ready, last seen) | up to three `CyberdeckReadout`s in `readouts:` of the `CyberdeckAppBar` | a row of `CyberdeckTag`s |
| How something stands (paid, late) | `CyberdeckTag` with a `tone:`; each tone has its own sign | coloured text |
| A setting with its switch | `CyberdeckSwitchListTile` in a `CyberdeckDataFrame` | `CyberdeckSwitch` set beside a text by hand |
| Fields of a form | Flutter's `Form` round a `Column` with `CyberdeckSpacing.regular` between them; `CyberdeckFormField` round a control without a name | labels written by hand |
| An answer that is needed before going on (delete, discard) | `showCyberdeckDialog` with a `CyberdeckDialog`, `isDestructiveAction: true` on it where something is lost | `showCyberdeckBottomSheet`, `showCyberdeckToast` |

## Rules

Each rule has a way to check it.

1. **One yellow button.** `CyberdeckButton.primary` is the one thing to press. Other acts are the plain
   `CyberdeckButton`, the least of them `CyberdeckButton.text`. An open dialog counts as a page.
   *Check: at most one `CyberdeckButton.primary` can be seen at a time.*
2. **Chosen is turned over.** A chosen tab, row or place becomes a block of yellow with dark words, by the part itself.
   *Check: nothing else is a block of yellow but the main button, and nothing chosen is only tinted.*
3. **Each colour has one meaning.** Yellow: do this, or this is chosen. Cyan: edges and links. Magenta: counts and charts.
   Green, amber and red come only through `CyberdeckTagTone` or a part's own marks. *Check: nothing is coloured for its looks.*
4. **Capitals are for names.** Titles, buttons and labels are drawn in condensed capitals by the parts: write them as normal
   words. What is read as a sentence stays `theme.textTheme.body`. *Check: no text in the code is typed in capitals.*
5. **Figures in one width.** Times, counts and measures are `theme.textTheme.mono`, with their unit, at the end of a row.
   *Check: the figures of a list stand exactly under each other.*
6. **The cut comes from the part.** Corners are cut at 45°, small on small parts and deep on cards. A box of your own takes
   `CyberdeckCutBorder`. *Check: no `BorderRadius` in the code.*
7. **Marks say something true.** Numbers in front of rows where the order counts, stripes on the first card and on a dialog
   that deletes, readouts for values the app has. *Check: say of each mark what it means.*
8. **Controls side by side are alike.** One height, one line of words, one weight of edge: only the yellow says which is the
   main one. *Check at 360: no button of a pair breaks into two lines.*
9. **Its own distances.** `CyberdeckSpacing.large` between boxes, `CyberdeckSpacing.regular` inside a card,
   `CyberdeckSpacing.small` between an icon and its word. *Check: no other number in a `SizedBox`, a `Padding` or the
   `spacing:` of a `Row` or `Column`.*

## Never

- No round corner, no soft shadow, no gradient: the boxes are flat.
- No made up machine talk ("SYS.OK // 0x3F"): every word and figure on the page is true and of use.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

CyberdeckTheme.of(context)

## App in the test

## More parts

### Page
- CyberdeckApp: The app itself: theme, dark theme, toasts, page motion.
- CyberdeckScreen: Every page: its bar, its scrolling body, its footer.
- CyberdeckPageRoute: Pushes a page.
- CyberdeckReadout: One value with its name, in a CyberdeckAppBar.
- CyberdeckHazard: A band of stripes over something that destroys.

### Forms
- CyberdeckSwitchListTile: A setting in one row with its switch.
- CyberdeckCheckboxListTile: A yes or no in one row with its box.
- CyberdeckHoldToConfirm: A button that has to be held, for a step that should never happen by accident.

### Over the page
- showCyberdeckDialog: Shows a dialog and gives back its answer.
