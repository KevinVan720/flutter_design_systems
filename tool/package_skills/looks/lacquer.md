---
look: lacquer
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the lacquer_ui package, the Art Deco design system: black and red lacquer
  and cream, strung with brass, in frames with stepped corners. Which part to use for what, its exact names and parameters,
  how a page is put together on a phone and a desktop, in dark and light, and a checklist to finish with. Use it whenever a
  Flutter app depends on lacquer_ui or imports package:lacquer_ui/lacquer_ui.dart and any screen, form, list, settings page,
  booking, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
lists:
  LacquerTextTheme: theme.textTheme.secondary
  LacquerColors: theme.colors.textMuted
  LacquerSpacing: LacquerSpacing.large
  LacquerTone: LacquerTone.success
fontLoader: lacquerLoadFonts
width: >-
  On a wide window the content is at most 1200 wide and stands in the middle, a form at most 640.
---

## Intro

Art Deco is a grand hotel of 1930: lacquer, brass strings, letters cut as if in stone, and everything set out from the
middle. One frame on a page is the showpiece; the rest are plain rows with a fine line between them.

## Set up

```sh
flutter pub add lacquer_ui lucide_icons_flutter
```

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const LacquerApp(
    title: 'Salon Aurora',
    debugShowCheckedModeBanner: false,
    home: TonightPage(),
  ),
);
```

`LacquerApp` is the whole app: light and dark after the device, the ground under every page, page motion, toasts, the words of
every part. Put no other app widget around it. An app that is dark only gets `brightness: Brightness.dark`. For a brand give
it `LacquerThemeData.from(metal: …, lacquer: …, brightness: Brightness.light)` as `theme:` and the same with
`Brightness.dark` as `darkTheme:`: the metal takes the brass's place, the lacquer the red's.

How much ornament the app wears is `ornament:` of `LacquerThemeData`: `LacquerOrnament.full` as Art Deco is drawn,
`LacquerOrnament.quiet` with less of it, `LacquerOrnament.plain` with the lines alone.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class TonightPage extends StatefulWidget {
  const TonightPage({super.key});

  @override
  State<TonightPage> createState() => _TonightPageState();
}

class _TonightPageState extends State<TonightPage> {
  int place = 0;
  bool reserved = false;

  Future<void> _reserve() async {
    final sure = await showLacquerDialog<bool>(
      context: context,
      builder: (context) => LacquerDialog(
        title: const Text('Two seats at half past eight?'),
        content: const Text('Row C, 64 euros. You pay at the door.'),
        actions: [
          LacquerButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          LacquerButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reserve'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => reserved = true);
    showLacquerToast(context, 'Your seats are C 7 and C 8');
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final text = LacquerTheme.of(context).textTheme;
    final tonight = LacquerCard(
      hero: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LacquerSpacing.regular,
        children: [
          Text(
            'The Blue Quartet',
            textAlign: TextAlign.center,
            style: text.display,
          ),
          const LacquerDivider(ornament: true),
          const LacquerDescriptionList(
            entries: [
              LacquerDescription(
                Text('Begins'),
                Text('Half past eight, mirror hall'),
              ),
              LacquerDescription(
                Text('Plays'),
                Text('Ravel, Debussy and one waltz'),
              ),
              LacquerDescription(Text('Seats left'), Text('14')),
            ],
          ),
          LacquerButton.primary(
            onPressed: reserved ? null : _reserve,
            child: Text(reserved ? 'Reserved' : 'Reserve two seats'),
          ),
        ],
      ),
    );
    final week = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LacquerSpacing.small,
      children: [
        const LacquerSectionHeader(Text('This week')),
        LacquerListGroup(
          children: [
            for (final (what, time, price) in const [
              ('Piano by candlelight', 'Wednesday, nine', '€24'),
              ('The Silver Trumpets', 'Thursday, half past eight', '€30'),
              ('Tea dance', 'Saturday, four', '€12'),
              ('Songs from the river', 'Sunday, seven', '€26'),
            ])
              LacquerListTile(
                title: Text(what),
                subtitle: Text(time),
                trailing: Text(price, style: text.figure),
                onTap: () {},
              ),
          ],
        ),
      ],
    );
    return LacquerScaffold(
      header: const Text('Salon Aurora'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        LacquerDestination(icon: Icon(LucideIcons.music), label: Text('Tonight')),
        LacquerDestination(
          icon: Icon(LucideIcons.ticket),
          label: Text('My seats'),
        ),
        LacquerDestination(icon: Icon(LucideIcons.map), label: Text('House')),
      ],
      body: LacquerScreen(
        maxWidth: 1200,
        topBar: const LacquerAppBar(title: Text('Tonight')),
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: LacquerSpacing.extraLarge,
                children: [
                  Expanded(child: tonight),
                  Expanded(child: week),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LacquerSpacing.extraLarge,
                children: [tonight, week],
              ),
      ),
    );
  }
}
```

- `LacquerScaffold` is the app's frame: its places stand in a bar at a phone's foot, in a rail from 600 wide and in a side
  column from 1024. `LacquerScaffold.branches` keeps each place's own pages.
- `LacquerScreen` is every page. Its body scrolls by itself, in the page's margins: put no `ListView` and no `Expanded`
  round it. `maxWidth:` of `LacquerScreen` is 1200 for a page of two columns and 640 for a form; left out, it is 1040.
  For a long list set `scroll: false` on it and give it a `ListView.builder`.
- A page with an act of its own (Save) has it as `footer:` of its `LacquerScreen`. On a phone it is as wide as the page:
  `SizedBox(width: phone ? double.infinity : null, child: …)`, with `phone` for a window under 600.
- Another page: `Navigator.of(context).push(LacquerPageRoute<void>(builder: (context) => const TonightPage()))`. Its
  `LacquerAppBar` takes `onBack: () => Navigator.of(context).pop()`.

## Choices

| The one subject of the page | `LacquerCard(hero: true)`, one to a page | several of them |
| Items of one kind, one under the other | `LacquerListTile`s in a `LacquerListGroup`, under a `LacquerSectionHeader` | a `LacquerCard` for each item |
| Cards of one kind in a row or a grid | `LacquerCard(ornament: LacquerCardOrnament.quiet)`, the frame made for repeating | `LacquerCard(hero: true)` for each |
| The facts of one thing (when, where, how much) | `LacquerDescriptionList` | a line of text with commas |
| How something stands (paid, late) | `LacquerTag` with a `tone:` | coloured text |
| A break in a frame | `LacquerDivider(ornament: true)`, once | `LacquerFan`: it is for an empty page |
| A setting with its switch | `LacquerSwitchListTile` in a `LacquerListGroup` | `LacquerSwitch` set beside a text by hand |
| Fields of a form | Flutter's `Form` round a `Column` with `LacquerSpacing.regular` between them; `LacquerField` round a control without a name | labels written by hand |
| An answer that is needed before going on (delete, discard) | `showLacquerDialog` with a `LacquerDialog` | `showLacquerBottomSheet`, `showLacquerToast` |

## Rules

Each rule has a way to check it.

1. **One showpiece.** What the page is about stands in one `LacquerCard(hero: true)`. A list stands under its
   `LacquerSectionHeader` and needs no frame. *Check: count the cards with `hero: true` on each page; one or none.*
2. **One main button.** `LacquerButton.primary`, brass in the dark and red in the light, is the one thing to press. Beside it
   stands the plain `LacquerButton`, as high and with one line of words; the least act is `LacquerButton.text`. An open dialog
   counts as a page. *Check: at most one filled button can be seen at a time.*
3. **From the middle.** In a frame and in a dialog names and words stand in the middle, and both sides are alike. Rows and
   forms begin at the start. *Check: fold the frame in your mind; the halves match.*
4. **Brass is a line.** Brass strings, rules and lozenges come from the parts. Brass is never a surface behind words, but for
   the main button. *Check: no `Color` in the page's code.*
5. **Cut letters for names.** `theme.textTheme.display` for the showpiece, `theme.textTheme.title` for a card's name,
   `theme.textTheme.body` to read. Capitals are drawn by `LacquerSectionHeader` and the buttons: write normal words.
   *Check: no `TextStyle`, no text typed in capitals.*
6. **Few words, well set.** A frame holds a name, a line and up to four facts. *Check at 360: the frame ends before the screen
   does, or its button is seen with it.*
7. **Red is chosen, green and amber speak.** The lacquer's red says what is chosen or the main act; how something stands comes
   through `LacquerTone`. *Check: no red for its looks.*
8. **Steps, not curves.** Corners step twice on frames and are square on small parts, from the parts themselves.
   *Check: no `BorderRadius` in the code.*
9. **Room round the frame.** `LacquerSpacing.extraLarge` between the showpiece and what follows, `LacquerSpacing.regular`
   inside it, `LacquerSpacing.small` under a `LacquerSectionHeader`. *Check: no other number in a `SizedBox`, a `Padding` or
   the `spacing:` of a `Row` or `Column`.*

## Never

- No ornament of your own: no fans in corners, no sunburst behind a title.
- No frame in a frame.
- No soft shadow, no gradient of gold.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

LacquerTheme.of(context)

## App in the test

## More parts

### Page
- LacquerApp: The app itself: theme, dark theme, ground, toasts, page motion.
- LacquerScreen: Every page: its bar, its scrolling body, its footer.
- LacquerPageRoute: Pushes a page.
- LacquerDescription: One line of a LacquerDescriptionList.
- LacquerFan: A brass fan over an empty page.

### Forms
- LacquerField: A name and a line of help round a control that has none of its own.
- LacquerSwitchListTile: A setting in one row with its switch.
- LacquerHoldToConfirm: A button that has to be held, for a step that should never happen by accident.

### Over the page
- showLacquerDialog: Shows a dialog and gives back its answer.
- LacquerContextMenu: Commands on a right click or a long press.
