---
look: ledger
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the ledger_ui package, the Ledger design system: an account book on warm
  paper, with ruled rows, dots between a name and its amount, and figures in a serif. Which part to use for what, its exact
  names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish
  with. Use it whenever a Flutter app depends on ledger_ui or imports package:ledger_ui/ledger_ui.dart and any screen, form,
  list, statement, budget, report, settings page, dialog, menu, chart, navigation or theme is to be made, changed or
  reviewed.
lists:
  LedgerSpacing: LedgerSpacing.s24
  LedgerTone: LedgerTone.moneyIn
  LedgerFigureSize: LedgerFigureSize.page
width: >-
  On a wide window the content starts at the side navigation and is at most 1200 wide, a form at most 640.
---

## Intro

Ledger is an account book: warm paper, dark rules over each section, dots that lead from a name to its amount, and one large
figure in a serif that the page is about. Nothing stands in a box that can stand on a line.

## Set up

```sh
flutter pub add ledger_ui lucide_icons_flutter
```

```dart
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const LedgerApp(
    currency: 'EUR',
    title: 'Stall Nine',
    debugShowCheckedModeBanner: false,
    home: SaturdayPage(),
  ),
);
```

`LedgerApp` is the whole app: light and dark after the device, the paper, page motion, toasts, the words of every part. Put
no other app widget around it. `currency:` of `LedgerApp` is the one place that says which money it is: every amount is
written in it, in the reader's own way. For a brand give it
`LedgerThemeData.from(accent: …, brightness: Brightness.light)` as `theme:` and the same with `Brightness.dark` as
`darkTheme:`: the accent takes the green's place, the paper stays.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class SaturdayPage extends StatefulWidget {
  const SaturdayPage({super.key});

  @override
  State<SaturdayPage> createState() => _SaturdayPageState();
}

class _SaturdayPageState extends State<SaturdayPage> {
  int place = 0;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final takings = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: const [
        LedgerHead.hero(Text('Taken today')),
        SizedBox(height: LedgerSpacing.s16),
        Center(child: LedgerFigure(412.60, size: LedgerFigureSize.hero)),
        SizedBox(height: LedgerSpacing.s24),
        LedgerFacts(
          facts: [
            LedgerFact.money('Best hour', 96.40, note: 'Ten to eleven'),
            LedgerFact('Sales', '38', note: 'Six more than last week'),
          ],
        ),
      ],
    );
    final sold = LedgerSection(
      head: const LedgerHead(Text('Sold'), note: Text('Amount')),
      child: LedgerRows(
        children: [
          for (final (what, how, amount) in const [
            ('Rye bread', '24 loaves', 132.00),
            ('Plum jam', '17 jars', 102.00),
            ('Eggs', '31 boxes', 108.50),
            ('Honey', '7 jars', 70.10),
          ])
            LedgerRow(
              title: Text(what),
              subtitle: Text(how),
              value: LedgerAmount(amount),
              onTap: () {},
            ),
        ],
      ),
    );
    final spent = LedgerSection(
      head: const LedgerHead(Text('Spent'), note: Text('Amount')),
      child: const LedgerRows(
        children: [
          LedgerRow(
            title: Text('Pitch for the day'),
            value: LedgerAmount(-45),
          ),
          LedgerRow(title: Text('Paper bags'), value: LedgerAmount(-8.90)),
        ],
      ),
    );
    return LedgerAppShell(
      brand: const Text('Stall Nine'),
      action: LedgerShellAction(
        icon: const Icon(LucideIcons.plus),
        label: 'New entry',
        onPressed: (context) {},
      ),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        LedgerNavItem(Icon(LucideIcons.bookOpen), 'Today'),
        LedgerNavItem(Icon(LucideIcons.calendarDays), 'Months'),
      ],
      body: LedgerScreen(
        topBar: const LedgerTopBar(
          title: Text('Saturday'),
          meta: Text('5 December'),
        ),
        body: wide
            ? Align(
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: LedgerSpacing.s56,
                    children: [
                      Expanded(child: takings),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: LedgerSpacing.s48,
                          children: [sold, spent],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LedgerSpacing.s48,
                children: [takings, sold, spent],
              ),
      ),
    );
  }
}
```

- `LedgerAppShell` is the app's frame: its places stand in a bar at a phone's foot, in a rail from 600 wide and in a side bar
  from 1024. `LedgerAppShell.branches` keeps each place's own pages. Its `action:` is the one act of every place, the green
  disc in a phone's bar.
- `LedgerScreen` is every page. On a phone the app's name, the `title:` of `LedgerApp`, stands at its head. Its body scrolls
  by itself, in the page's margins: put no `ListView` and no `Expanded` round it. It is as wide as the window: a
  `ConstrainedBox` holds a page to 1200, as above. A page that is one form is a `LedgerScreen.form`, at most 640 wide, with
  `LedgerSpacing.s24` between its fields. For a long list set `scrollable: false` on `LedgerScreen` and give it a
  `ListView.builder`.
- A pushed page with an act of its own (Save) has it as `footer:` of its `LedgerScreen`. By itself it is as
  wide as the page on a phone and as wide as its words from 600 wide: put no `Row` round it.
- Another page: `Navigator.of(context).push(LedgerPageRoute<void>(builder: (context) => const SaturdayPage()))`. The way back
  comes by itself.

## Choices

| A name and its amount | `LedgerRow` with a `LedgerAmount` as `value:`, in `LedgerRows` | a table with two columns, or a card |
| The one amount of a page | `LedgerFigure` with `LedgerFigureSize.hero` under a `LedgerHead.hero` | large text of your own |
| Two to four facts beside it | `LedgerFacts` | a row of cards |
| A section of a page | `LedgerSection` with a `LedgerHead`: a dark rule and its name | a card with a title |
| The entries of days | `LedgerRegister` with a `LedgerDayGroup` for each day | `LedgerDataTable`: that is for sorting and choosing |
| How much of a budget is used | `LedgerGauge` | `LedgerProgressBar`: that is for work under way |
| A receipt, a note, a cheque | `LedgerSlip`: a slip laid on the page | `LedgerSlip` round every section |
| A setting with its switch | `LedgerRow` with a `LedgerSwitch` as `trailing:` | `LedgerSwitch` set beside a text by hand |
| Fields of a form | `LedgerTextField`s and `LedgerDateField`s on a `LedgerScreen.form`; `LedgerField` round a control without a name | fields in boxes |
| An answer that is needed before going on (delete, discard) | `LedgerDialog.show`, with `LedgerDialogType.destructive` where something is lost | `LedgerSheet`, `LedgerToast.show` |

## Rules

Each rule has a way to check it.

1. **Lines, not boxes.** Sections begin with the dark rule of a `LedgerHead`, rows are parted by thin rules from
   `LedgerRows`. Only a loose paper is a `LedgerSlip`. *Check: count the boxes on the page: at most one.*
2. **Every amount is a `LedgerAmount`.** Or a `LedgerFigure`: they write the currency, the sign and the cents in the reader's
   own way. *Check: no `€` and no `$` typed in the code.*
3. **One large figure.** The amount the page is about is a `LedgerFigure`, once. All others stay small in their rows.
   *Check: half close your eyes; one figure stays.*
4. **Amounts stand under each other.** At the end of the row, with the dots leading to them, all with the same number of
   decimals. *Check: lay a ruler along the last figures of a section.*
5. **Green is money that came in, red is too much.** `LedgerTone.moneyIn` and `LedgerTone.over`; what is spent stays in plain
   ink. *Check: no amount is red just because it was paid.*
6. **One green button.** `LedgerButton.filled`, or the `LedgerShellAction` of the frame; other acts are the ringed
   `LedgerButton`, as high and with one line of words, or `LedgerButton.text`. An open dialog counts as a page.
   *Check: at most one green button can be seen at a time.*
7. **Three hands.** The serif is for names of pages and large figures, small capitals for the names of columns, the plain type
   for all else, each from its part. *Check: no `TextStyle`, no text typed in capitals.*
8. **Say when.** Every page of figures names its day or its month, in `meta:` of its `LedgerTopBar`. *Check: no sum without a
   time.*
9. **Its own distances.** `LedgerSpacing.s48` between sections, `LedgerSpacing.s56` between columns, `LedgerSpacing.s24`
   between fields. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No cards side by side for figures: `LedgerFacts` rules them.
- No stains, no torn edges, no handwriting: the paper is clean.
- No bright colour in a chart: ink, green and hatching are enough.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

context.ledgerTheme

## App in the test

currency: 'EUR',
title: 'Stall Nine',

## More parts

### Page
- LedgerApp: The app itself: currency, theme, dark theme, paper, toasts, page motion.
- LedgerScreen: Every page: its head, its scrolling body, its footer.
- LedgerPageRoute: Pushes a page.
- LedgerShellAction: The one act of an app, in its LedgerAppShell.
- LedgerFigure: The one large amount of a page.
- LedgerAmount: An amount in a row.
- LedgerDateTab: A day on a small slip, before a row.

### Forms
- LedgerField: A name and a line of help round a control that has none of its own.
- LedgerHoldToConfirm: A button that has to be held, for a step that should never happen by accident.

### Over the page
- LedgerDialog: A question on a slip in the middle, shown by LedgerDialog.show.
