---
look: nothing
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the nothing_ui package, the Nothing OS design system: which component to
  use for what, its exact names and parameters, how a page is made for a phone and a desktop, in light and dark mode, and a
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

Nothing OS is black, white and grey, with round buttons on flat cards and large numbers made of dots. The title of a page is
large and moves into its bar when the page scrolls. One accent colour marks the one thing that matters most.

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

`NothingApp` is the whole app: light and dark mode, page transitions, toasts and the texts of all components. Put no other
app widget around it. A brand's colour replaces the accent colour, `NothingThemeData.light(accent: …)` and the same for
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

- A page that scrolls is a `CustomScrollView`: `NothingSliverAppBar`, whose title is large at first and gets smaller, then
  `NothingSliverPage`, which has the content in the middle of the page. For hundreds of rows put a
  `NothingSliverListGroup` into that. A page that doesn't scroll is a `Column` with a `NothingAppBar`.
- A page that scrolls has no fixed height: a `Row` in it needs `crossAxisAlignment: CrossAxisAlignment.start`.
- A button is beside what it is for, as in the card above. The main button of a whole page is a
  `NothingFloatingActionButton` on a phone, or the `action:` of a `NothingScaffold`; a form has it below its last field, with
  `expand: true` on `NothingButton.primary`.
- Two to five main pages: `NothingScaffold.branches` with a page for each. It is a bar at the bottom of a phone and a
  sidebar from 900 wide.
- Another page: `Navigator.of(context).push(NothingPageRoute<void>(builder: (context) => const FocusPage()))`. The
  back button comes by itself.
- A form is checked when it is sent: give `NothingTextField` a `validator:`, put the fields into Flutter's `Form` with
  a `GlobalKey<FormState>` as its key, and let the button call `form.currentState!.validate()`. Each error is then shown at
  its field.

## Choices

| A page of settings | `NothingListGroup` for each subject, with `NothingListTile.toggle` for what is on or off and `NothingListTile` with a `subtitle:` that says what is set | a `NothingSwitch` beside a text |
| The switch that a whole page is about | `NothingListTile.toggle(isMain: true)` alone in the first group | the first row of a long group |
| Fields of a form | `NothingTextField`; any other control in a `NothingField` with a label | a `Text` above a control |
| A count or an amount of time that the page is about | `Text` in `theme.textTheme.figure` in a `NothingCard` | text made of dots, or a `NothingStat` in capitals |
| A running timer | `NothingGauge.dial` with the time in its middle | `NothingProgressBar` |
| A few numbers beside each other | `NothingStat` in a `Row` | several numbers made of dots |
| A page with nothing on it yet | `NothingDotPicture` above a line of text, or `NothingStatusView` | a drawing in colour |

## Rules

Each rule has a way to check it.

1. **Black, white and grey.** The components have their greys; nothing gets a colour as decoration. For a state use a
   `NothingTone` on a `NothingTag` or a `NothingBanner`, with a word. *Check: without colours the page would lose only its
   accent colour and its errors.*
2. **One thing in the accent colour.** That is what is running, or the one button that matters most: `NothingButton.accent`,
   the hand of a `NothingGauge.dial`. *Check: the accent colour is there once on a page; none is fine.*
3. **One main button.** `NothingButton.primary` is filled, and there is one; with `NothingButton.accent` on the page there is
   none. All others are `NothingButton` or `NothingButton.text`. *Check: count them; an open dialog counts as a page of its
   own.*
4. **Dots only for numbers.** `theme.textTheme.figure` is for one short number, up to about five characters, once in a card.
   A clock that counts seconds uses `theme.textTheme.clock`. *Check: no word, no list and no date is made of dots.*
5. **The font with serifs is for the title of a page.** `NothingSliverAppBar` and `NothingAppBar` use it; other titles are in
   the font of the text, in a `NothingSectionHeader`. *Check: only one title on a page has serifs.*
6. **Flat.** A card differs from the page only in its colour, without a shadow or an outline. `NothingListGroup` has cards
   already: put it into no `NothingCard`, and no card into a card. *Check: no `BoxShadow`, no `Border`, and no card in a
   card.*
7. **Round buttons.** Buttons have round ends, and an icon alone is in a round `NothingIconButton`. *Check: no square button,
   and no icon on a coloured square.*
8. **Rows say what they do.** A `NothingListTile` has a `title:` of one to three words and a `subtitle:` in plain words; it
   needs no icon. *Check: no group where only some rows have an icon.*
9. **The same spaces everywhere.** 16 in a card and between cards, 24 between two columns, 8 between things in a row.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
10. **Not too wide.** `NothingSliverPage` and its bar are at most 1200 wide; give both `maxWidth: 760` for a form, settings
    or one list. *Check at 1440: no field is wider than 760, and no page with several sections is one narrow column beside an
    empty half.*

## Never

- No letters made of dots, no dotted lines as decoration, no pictures of the phone's lights.
- No gradients, and nothing transparent on the page: it can be seen only through the bar at the bottom.
- No name, logo or picture of the company: this design system only follows its system.

## Check

- [ ] The ten rules above, each with its check.

## Theme

NothingTheme.of(context)

## App in the test

## More parts

### Page
- NothingApp: The whole app, with light and dark mode and toasts.
- NothingSliverAppBar: The bar of a page that scrolls, with a large title that moves into it.
- NothingSliverPage: The content below that bar: one column in the middle, at most 1200 wide.
- NothingSliverListGroup: A group of hundreds of rows in a page that scrolls.
- NothingPageRoute: Opens a page with the `Navigator`.
- NothingDestination: A page of the app's navigation.

### Icons and pictures
- NothingIcon: An icon of Nothing OS.
- NothingDotPicture: A small picture made of dots, for an empty page.

### Rows and forms
- NothingField: A label, a help text and an error for any control.
- NothingDateField: A field for typing a day.
- NothingHoldToConfirm: A button that is held, for what can't be undone.

### Over the page
- showNothingDialog: Opens a dialog and returns what it was closed with.
- showNothingDatePicker: Opens a dialog with a calendar and returns the chosen day.
- NothingSheet: A sheet at the bottom, with a title, its content and buttons.
- NothingSideSheet: A sheet at the side.
- NothingContextMenu: A menu that opens on a right click or a long press.
