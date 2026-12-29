---
look: nothing
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the nothing_ui package, the Nothing OS design system: which part to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on nothing_ui or imports
  package:nothing_ui/nothing_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  NothingTextTheme: theme.textTheme.body
  NothingColors: theme.colors.accent
  NothingTone: NothingTone.success
  NothingIcons: NothingIcon(NothingIcons.add)
---

## Intro

Nothing OS is black, white and grey: pills and discs on flat cards, figures made of dots, the name of a page in a slab
serif that shrinks into its bar. One accent marks the one thing that matters.

## Set up

```sh
flutter pub add nothing_ui
```

```dart
import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(
  NothingApp(
    title: 'Focus',
    debugShowCheckedModeBanner: false,
    theme: NothingThemeData.light(),
    darkTheme: NothingThemeData.dark(),
    home: const FocusPage(),
  ),
);
```

`NothingApp` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no other
app widget around it. A brand's colour takes the accent's place, `NothingThemeData.light(accent: …)` and the same for
`NothingThemeData.dark`; the rest stays grey.

Icons are `NothingIcon(NothingIcons.timer)`.

## A page

```dart
class FocusPage extends StatefulWidget {
  const FocusPage({super.key});

  @override
  State<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends State<FocusPage> {
  bool running = true;
  bool quiet = true;
  final on = <String>{'Hold back messages'};

  Future<void> _toggle() async {
    if (running) {
      final sure = await showNothingDialog<bool>(
        context: context,
        builder: (context) => NothingDialog(
          title: const Text('Stop now?'),
          content: const Text('Eighteen minutes are left.'),
          actions: [
            NothingButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Go on'),
            ),
            NothingButton.primary(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Stop'),
            ),
          ],
        ),
      );
      if (sure != true || !mounted) return;
      showNothingToast(context, const Text('Seven minutes kept'));
    }
    setState(() => running = !running);
  }

  @override
  Widget build(BuildContext context) {
    final text = NothingTheme.of(context).textTheme;
    final timer = NothingCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('Reading', style: text.body),
          Center(
            child: NothingGauge.dial(
              value: 18 / 25,
              size: 200,
              semanticLabel: 'Eighteen of 25 minutes are left',
              child: Text('18', style: text.figure),
            ),
          ),
          NothingButton.accent(
            expand: true,
            onPressed: _toggle,
            child: Text(running ? 'Stop' : 'Start'),
          ),
        ],
      ),
    );
    final settings = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        NothingListGroup(
          children: [
            NothingListTile.toggle(
              isMain: true,
              title: const Text('Quiet hours'),
              value: quiet,
              onChanged: (next) => setState(() => quiet = next),
            ),
          ],
        ),
        NothingListGroup(
          children: [
            for (final (name, note) in const [
              ('Hold back messages', 'They come when you are done'),
              ('Let calls through', 'From people you know'),
              ('Grey screen', 'Until the time is up'),
            ])
              NothingListTile.toggle(
                title: Text(name),
                subtitle: Text(note),
                value: on.contains(name),
                onChanged: (next) =>
                    setState(() => next ? on.add(name) : on.remove(name)),
              ),
          ],
        ),
      ],
    );
    final week = NothingCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('Hours this week', style: text.body),
          const NothingBarChart(
            height: 160,
            semanticLabel: 'Hours of focus on each day of this week',
            categories: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
            series: [
              NothingChartSeries(
                label: 'Hours',
                points: [
                  NothingChartPoint(0, 2),
                  NothingChartPoint(1, 3),
                  NothingChartPoint(2, 1),
                  NothingChartPoint(3, 4),
                  NothingChartPoint(4, 2),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    return CustomScrollView(
      slivers: [
        const NothingSliverAppBar(title: 'Focus'),
        NothingSliverPage(
          sliver: SliverToBoxAdapter(
            child: MediaQuery.sizeOf(context).width >= 1024
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 24,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 16,
                          children: [timer, week],
                        ),
                      ),
                      Expanded(child: settings),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [timer, settings, week],
                  ),
          ),
        ),
      ],
    );
  }
}
```

- A page that scrolls is a `CustomScrollView`: `NothingSliverAppBar`, whose name stands large and shrinks as the page goes
  up, then `NothingSliverPage`, which holds what is under it in the middle. For hundreds of rows give that a
  `NothingSliverListGroup`. A page that doesn't scroll is a `Column` with a `NothingAppBar`.
- Because the page scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- The act stands by what it acts on, as in the card above. An act for the whole page is a `NothingFloatingActionButton` on
  a phone and `action:` of `NothingScaffold` with places; a form has it under its last field, `expand: true` on
  `NothingButton.primary`.
- Two to five main places: `NothingScaffold.branches` with a page for each. It is a floating bar on a phone, a rail from 600
  and a sidebar from 1024.
- Another page: `Navigator.of(context).push(NothingPageRoute<void>(builder: (context) => const FocusPage()))`. The bar shows
  its way back by itself.
- A form is checked when it is sent: `NothingTextField` takes a `validator:`, the fields stand in Flutter's `Form` with
  a `GlobalKey<FormState>` as its key, and the button calls `form.currentState!.validate()`. What is wrong then stands
  at its field.

## Choices

| A page of settings | `NothingListGroup` for each subject, with `NothingListTile.toggle` for what is on or off and `NothingListTile` with a `subtitle:` that says what is set | `NothingSwitch` set beside a text by hand |
| The switch a whole page hangs on | `NothingListTile.toggle(isMain: true)` alone in the first group | the first row of a long group |
| Fields of a form | `NothingTextField`; any other control under a name in a `NothingField` | a `Text` over a control |
| A count or an amount of time that the page is about | `Text` in `theme.textTheme.figure` in a `NothingCard` | words in dots, or a `NothingStat` in capitals |
| Time that runs | `NothingGauge.dial` with the time in its middle | `NothingProgressBar` |
| A few figures side by side | `NothingStat` in a `Row` | several figures in dots |
| A page with nothing on it yet | `NothingDotPicture` over a line of words, or `NothingStatusView` | a drawing in colour |

## Rules

Each rule has a way to check it.

1. **Black, white and grey.** Parts bring their greys; nothing is coloured to look nice. A state has a `NothingTone` on a
   `NothingTag` or a `NothingBanner`, with a word. *Check: turn the page grey in your mind; nothing but the accent and what
   is wrong is lost.*
2. **One thing in the accent.** What runs, what is picked, the one key: `NothingButton.accent`, the hand of a
   `NothingGauge.dial`, the day in a calendar. *Check: one accent on a page; none is fine.*
3. **One main button.** `NothingButton.primary` is filled, and there is one; with `NothingButton.accent` on the page there is
   none. Every other is `NothingButton` or `NothingButton.text`. *Check: count them; an open dialog counts as a page of its
   own.*
4. **Dots for figures only.** `theme.textTheme.figure` sets one short number, up to about five signs, once in a card. A
   clock that counts seconds takes `theme.textTheme.clock`. *Check: no word, no list and no date is in dots.*
5. **The slab serif names pages.** `NothingSliverAppBar` and `NothingAppBar` set it; headings on the page stay in the words'
   face, in `NothingSectionHeader`. *Check: one name in it on a page.*
6. **Flat.** A card is one step off the page, with no shadow and no edge. `NothingListGroup` is a card already: it stands in
   no `NothingCard`, and no card stands in a card. *Check: no `BoxShadow`, no `Border`; follow each card down.*
7. **Pills and discs.** Buttons are pills, an icon alone stands in a round `NothingIconButton`. *Check: no square button, and
   no icon in a coloured tile.*
8. **Rows say what they do.** A `title:` of one to three words and a `subtitle:` in plain words on `NothingListTile`; a row
   needs no icon. *Check: no group where only some rows have an icon.*
9. **Its own distances.** 16 in a card and between cards, 24 between two columns, 8 between things in a row.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
10. **A width for reading.** `NothingSliverPage` and its bar hold a page to 1200; give both `maxWidth: 760` for a form,
    settings or one list. *Check at 1440: no field is wider than 760, and no page of several parts is one narrow column
    beside an empty half.*

## Never

- No dotted letters, no dotted lines as decoration, no pictures of the phone's lights.
- No gradient, no glass on the page: only the bar that floats over it lets it through.
- No name, sign or picture of the company: this is a look after its system.

## Check

- [ ] The ten rules above, each by its own check.

## Theme

NothingTheme.of(context)

## App in the test

## More parts

### Page
- NothingApp: The app itself: the look in light and dark mode, page motion, toasts.
- NothingSliverAppBar: The bar of a page that scrolls: the page's name stands large under it and shrinks into it.
- NothingSliverPage: What stands under that bar: one column in the middle, at most 1200 wide.
- NothingSliverListGroup: A group of hundreds of rows in a page that scrolls.
- NothingPageRoute: Pushes a page.
- NothingDestination: One place of the app shell.

### Marks
- NothingIcon: An icon in the look's weight.
- NothingDotPicture: A small picture made of dots, for an empty page.

### Rows and forms
- NothingField: Any control with its name over it and its help or error under it.
- NothingDateField: A day typed in a form.
- NothingHoldToConfirm: A button that fills while it is held, for what can't be undone.

### Over the page
- showNothingDialog: Opens a dialog and waits for its answer.
- showNothingDatePicker: Asks for one day in a dialog.
- NothingSheet: The panel of a bottom sheet: a title, its content, its buttons.
- NothingSideSheet: The panel of a side sheet.
- NothingContextMenu: Commands on a right click or a long press.
