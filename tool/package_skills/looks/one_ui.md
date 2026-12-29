---
look: one_ui
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the one_design_ui package, the One UI design system: which part to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on one_design_ui or imports
  package:one_design_ui/one_design_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  OneTextTheme: theme.textTheme.body
  OneColors: theme.colors.inkSoft
  OneTone: OneTone.success
  OneIcons: OneIcon(OneIcons.add)
---

## Intro

One UI is for one hand: a page rests with its name large in an empty upper part, so what people press lies under the
thumb. White groups with large corners on pale grey, thick sliders, one blue, and buttons that float over the foot.

## Set up

```sh
flutter pub add one_design_ui
```

```dart
import 'package:one_design_ui/one_design_ui.dart';

void main() => runApp(
  OneApp(
    title: 'Rooms',
    debugShowCheckedModeBanner: false,
    home: const RoomPage(),
  ),
);
```

`OneApp` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no other app
widget around it; an app that has to keep its own puts `OneHost` in its `builder:`. For a brand's colour give it two themes: `OneThemeData.light(colors: OneColors.from(…))` as `theme:` and
the dark one as `darkTheme:`.

Icons are `OneIcon(OneIcons.bell)`.

## A page

```dart
class RoomPage extends StatefulWidget {
  const RoomPage({super.key});

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  static const lamps = [
    ('Ceiling', 'Warm white', OneIcons.brightness),
    ('Reading lamp', 'Beside the sofa', OneIcons.sun),
    ('Shelf', 'Dims at ten', OneIcons.moon),
  ];

  final on = <String>{'Reading lamp', 'Shelf'};
  double light = .45;
  double warmth = .7;

  Future<void> _off() async {
    final sure = await showOneDialog<bool>(
      context: context,
      builder: (context) => OneDialog(
        title: const Text('Turn everything off?'),
        content: const Text('The heating stays as it is.'),
        actions: [
          OneButton.text(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          OneButton.text(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Turn off'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(on.clear);
    showOneToast(context, const Text('Everything is off'));
  }

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final list = OneListGroup(
      header: const Text('Lamps'),
      children: [
        for (final (name, note, icon) in lamps)
          OneListTile(
            leading: OneIcon(icon),
            title: Text(name),
            subtitle: Text(note),
            trailing: OneSwitch(
              semanticLabel: name,
              value: on.contains(name),
              onChanged: (next) =>
                  setState(() => next ? on.add(name) : on.remove(name)),
            ),
          ),
      ],
    );
    final levels = OneCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('Brightness', style: theme.textTheme.bodyStrong),
          OneSlider(
            semanticLabel: 'Brightness',
            value: light,
            onChanged: (next) => setState(() => light = next),
          ),
          Text('Warmth', style: theme.textTheme.bodyStrong),
          OneSlider(
            semanticLabel: 'Warmth',
            value: warmth,
            onChanged: (next) => setState(() => warmth = next),
          ),
        ],
      ),
    );
    return OneScreen(
      appBar: OneSliverAppBar(
        title: const Text('Living room'),
        subtitle: Text('${on.length} lamps on'),
      ),
      foot: OneFootButtons(
        children: [
          OneButton(
            onPressed: on.isEmpty ? null : _off,
            child: const Text('All off'),
          ),
          OneButton.primary(
            onPressed: () => setState(() => light = .2),
            child: const Text('Film evening'),
          ),
        ],
      ),
      slivers: [
        SliverToBoxAdapter(
          child: MediaQuery.sizeOf(context).width >= 1024
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 20,
                  children: [
                    Expanded(child: list),
                    Expanded(child: levels),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: [list, levels],
                ),
        ),
      ],
    );
  }
}
```

- `OneScreen` scrolls by itself and holds the bar, the content and the foot on one column, 1200 wide. A form, settings or one
  list takes `maxWidth: OneScreen.forms`, which is 760. For hundreds of rows put a `OneSliverListGroup`
  among its `slivers:`.
- Because the page scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- The act floats over the foot: `OneFootButtons` with one or two buttons as `foot:` of `OneScreen`. In the bar stand icon
  buttons only.
- Two to five main places: `OneScaffold.branches` with a first page for each. It is a floating bar on a phone, icons at the side from 760
  and a list with names from 1100; its `floatingAction:` is a `OneFloatingActionButton` beside the bar.
  Each place keeps the pages opened in it.
- Another page: `Navigator.of(context).push(OnePageRoute<void>(builder: (context) => const RoomPage()))`. It begins with the
  small name, and the bar shows its way back by itself.
- A form is checked when it is sent: `OneTextField` takes a `validator:`, the fields stand in Flutter's `Form` with a
  `GlobalKey<FormState>` as its key, and the button calls `form.currentState!.validate()`. What is wrong then stands at
  its field.

## Choices

| A page of settings | `OneListGroup` for each subject, `OneListTile` with a `OneSwitch` as `trailing:` | a `OneCard` for each setting |
| A setting that is on or off and has a page of its own | `OneListTile(split: true)`: words open it, the switch turns it | two rows |
| The first page of settings | `OneTile` as `leading:` of `OneListTile`, a colour for each subject | `OneTile` in every list |
| A level | `OneSlider`, as wide as its card | `OneNumberField` |
| Search over what the page holds | `OneSearchField(isFloating: true)` as `foot:` of `OneScreen` | `OneSearchField` at the top of a phone |
| Yes or no | `OneDialog` with two `OneButton.text` | `OneButton.primary` in a dialog |
| A page about the person who holds the phone (a day, health) | `glow:` on `OneScreen`, once in the app | `glow:` on every page |

## Rules

Each rule has a way to check it.

1. **The top is for looking, the foot for pressing.** The name rests in the empty part that `OneSliverAppBar` leaves; what
   is pressed often is in the lower two thirds. *Check at 402: no button a page needs stands in the top bar.*
2. **One blue button.** `OneButton.primary` is the page's act, in `OneFootButtons` or as the `OneFloatingActionButton`, never
   both. The one beside it is a plain `OneButton`. *Check: at most one can be seen.*
3. **White groups on grey.** Rows stand in a `OneListGroup`, other things in a `OneCard`; neither has an outline, and no
   group stands in a card. *Check: no `Border`, no `BoxShadow`; follow each card down.*
4. **Only what floats has a shadow.** That is the bar with places, the foot and a dialog; the parts bring it.
   *Check: scroll; nothing that moves with the page has a shadow.*
5. **Blue is for what is on.** A switch, a slider, the open place, the one button. A disc with a colour is for the first page
   of settings only. *Check: turn everything off; only the button is blue.*
6. **Large corners, one inside the other.** The parts keep them. *Check: no `ClipRRect` and no `BorderRadius` of yours but
   round a picture.*
7. **Words under words.** A row says its name, and under it in grey what is set now. *Check: no row ends in a sentence.*
8. **Text styles by role.** `theme.textTheme.bodyStrong` for a part's name in a card, `theme.textTheme.body` to read,
   `theme.textTheme.secondary` for a note, `theme.textTheme.display` for the one large figure. Quieter words take
   `theme.colors.inkSoft`. *Check: no `TextStyle(`.*
9. **Its own distances.** 20 between groups and between two columns, 12 in a card. *Check: no other number in a `SizedBox`,
   a `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No small name at the top of a first page, and no row of words as buttons in the bar.
- No arrow at the end of a row that opens a page: the row itself says it.
- No name, sign, icon or typeface of the company: this is a look after its system.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

OneTheme.of(context)

## App in the test

## More parts

### Page
- OneApp: The app itself: the look in light and dark mode, page motion, toasts.
- OneScreen: One page: its bar, what is on it, and what floats at its foot.
- OneSliverAppBar: The large name in the empty upper part, which shrinks as the page goes up.
- OneFootButtons: One or two buttons floating over the foot of a page.
- OneSliverListGroup: A group for hundreds of rows.
- OnePageRoute: Pushes a page.
- OnePage: A page in a router's list.
- OneHost: The look in a MaterialApp or another app widget, in its builder.
- OneDestination: One place of the app shell.
- OneFeel: The look's settings (accent, corners, empty part, shadows), for the app or one part.
- OneIcon: An icon with round lines.

### Rows and forms
- OneTile: A small disc in a colour with a white icon, before a row that opens settings.
- OneField: Any control with its name over it and its help or error under it.
- OneDateField: A day typed in a form.
- OneHoldToConfirm: A button that fills while it is held, for what can't be undone.

### Over the page
- showOneDialog: Opens a dialog and waits for its answer.
- OneActionSheet: A few things to do with one thing.
- OneSideSheet: A sheet as tall as the window at its side.
- OneContextMenu: Commands on a right click or a long press.
