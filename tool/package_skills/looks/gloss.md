---
look: gloss
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the gloss_ui package, the Gloss design system: glossy jade keys, pearl
  beads and glass tubes on glazed porcelain. Which part to use for what, its exact names and parameters, how a page is put
  together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app
  depends on gloss_ui or imports package:gloss_ui/gloss_ui.dart and any screen, form, list, settings page, tracker, player,
  dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
lists:
  GlossTextTheme: theme.textTheme.secondary
  GlossColors: theme.colors.textSecondary
  GlossSpacing: GlossSpacing.large
  GlossTagTone: GlossTagTone.success
fontLoader: glossLoadFonts
---

## Intro

Gloss is a well made thing of porcelain and glass: keys that shine, tubes that fill with green, rows laid in a hollow of the
glaze. One key is filled with jade, and it is the one to press.

## Set up

```sh
flutter pub add gloss_ui lucide_icons_flutter
```

```dart
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const GlossApp(
    title: 'Cellar',
    debugShowCheckedModeBanner: false,
    home: CellarApp(),
  ),
);
```

`GlossApp` is the whole app: light and dark after the device, the porcelain under every page, page motion, toasts, the words
of every part. Put no other app widget around it. For a brand give it `GlossThemeData.from(gel: …)` as `theme:` and
the same with `brightness: Brightness.dark` as `darkTheme:`: the gel takes the jade's place, the porcelain stays.

`GlossStyle(depth: …)` is how high a part stands, 1 as Gloss is drawn and 0 flat; `glaze:` of `GlossThemeData` is how much the
whole app shines.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
/// The app's places. Each keeps its own pages.
class CellarApp extends StatelessWidget {
  const CellarApp({super.key});

  @override
  Widget build(BuildContext context) => GlossAppShell(
    header: const GlossBrand('Cellar'),
    destinations: const [
      GlossDestination(icon: Icon(LucideIcons.beaker), label: Text('Jars')),
      GlossDestination(icon: Icon(LucideIcons.bookOpen), label: Text('Recipes')),
    ],
    branches: [(_) => const JarsPage(), (_) => const RecipesPage()],
  );
}

class JarsPage extends StatefulWidget {
  const JarsPage({super.key});

  @override
  State<JarsPage> createState() => _JarsPageState();
}

class _JarsPageState extends State<JarsPage> {
  bool tasted = false;

  void _taste() {
    setState(() => tasted = true);
    showGlossToast(context, const Text('Noted: ginger beer, day 5'));
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final text = GlossTheme.of(context).textTheme;
    final next = GlossCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: GlossSpacing.regular,
        children: [
          Text('Ginger beer', style: text.title),
          const Center(
            child: GlossGauge(
              value: 21,
              min: 10,
              max: 30,
              label: 'In the jar',
              valueFormat: RawChartValueFormat(suffix: ' °C'),
            ),
          ),
          const GlossMeter(
            label: Text('Ready on Friday'),
            value: 5 / 7,
            valueText: Text('Day 5 of 7'),
          ),
          GlossButton.filled(
            onPressed: tasted ? null : _taste,
            child: Text(tasted ? 'Tasted today' : 'Taste it'),
          ),
        ],
      ),
    );
    final others = GlossWell(
      children: [
        for (final (name, day, state, tone) in const [
          ('Kimchi', 'Day 12 of 21', 'On its way', GlossTagTone.neutral),
          ('Pickled plums', 'Day 30 of 30', 'Ready', GlossTagTone.success),
          ('Sauerkraut', 'Day 3 of 28', 'On its way', GlossTagTone.neutral),
          ('Sourdough', 'Fed on Monday', 'Hungry', GlossTagTone.danger),
        ])
          GlossListTile(
            title: Text(name),
            subtitle: Text(day),
            trailing: GlossTag(Text(state), tone: tone),
            onTap: () {},
          ),
      ],
    );
    return GlossScreen(
      topBar: GlossTopBar(
        title: const Text('Jars'),
        large: true,
        actions: [
          GlossIconButton(
            icon: const Icon(LucideIcons.plus),
            tooltip: 'Add a jar',
            onPressed: () {},
          ),
        ],
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: GlossSpacing.extraLarge,
              children: [
                Expanded(child: next),
                Expanded(child: others),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: GlossSpacing.large,
              children: [next, others],
            ),
    );
  }
}

class RecipesPage extends StatelessWidget {
  const RecipesPage({super.key});

  @override
  Widget build(BuildContext context) => GlossScreen(
    topBar: const GlossTopBar(title: Text('Recipes'), large: true),
    body: GlossStateView(
      state: GlossState.empty,
      title: const Text('No recipes yet'),
      message: const Text('Write down how your best jar was made.'),
      actions: [
        GlossButton.filled(onPressed: () {}, child: const Text('New recipe')),
      ],
    ),
  );
}
```

- `GlossAppShell` is the app's frame: its places stand in a bar at a phone's foot, in a rail from 600 wide and in a sidebar
  from 1024, each with its own pages from `branches:`. One act that belongs to every place is a `GlossActKey` as `action:` of
  `GlossAppShell`; a page has no `GlossButton.filled` then.
- `GlossScreen` is every page. Its body scrolls by itself, in the page's margins and at most 1080 wide: put no `ListView` and
  no `Expanded` round it. A page that is one form keeps it in a `ConstrainedBox` of 760. For a long list set `scroll: false`
  on it and give it a `ListView.builder`.
- A page with an act of its own (Save) has it as `footer:` of its `GlossScreen`.
- Another page: `Navigator.of(context).push(GlossPageRoute<void>(builder: (context) => const JarsPage()))`. Its `GlossTopBar`
  takes `onBack: () => Navigator.of(context).pop()`.

## Choices

| Items of one kind, one under the other | `GlossListTile`s in a `GlossWell` | a `GlossCard` for each item |
| How far a day, a jar or a goal has come | `GlossMeter` with its `label:` and `valueText:` | `GlossGauge`: that is for a reading |
| A reading with a scale (heat, speed) | `GlossGauge` in the `GlossCard` it belongs to | large text in a `GlossCard` |
| How something stands (ready, late) | `GlossTag` with a `tone:` | coloured text |
| A setting with its switch | `GlossListTile` with a `GlossSwitch` as `trailing:`, in a `GlossWell` | `GlossSwitch` set beside a text by hand |
| Things to do with a row | `GlossMenu` as `trailing:` of the `GlossListTile`, and the same acts behind a `GlossSwipeRow` for a finger | `GlossSwipeRow` alone: a mouse can't find it |
| Fields of a form | `GlossForm` with `GlossTextFormField`s, `GlossSpacing.regular` between them | labels written by hand |
| A list with nothing in it yet | `GlossStateView(state: GlossState.empty)`, with the first act on it | a blank space |
| An answer that is needed before going on (delete, discard) | `showGlossDialog` with a `GlossDialog` and its `GlossDialogAction`s | `showGlossSheet`, `showGlossToast` |

## Rules

Each rule has a way to check it.

1. **One jade key.** `GlossButton.filled`, or the `GlossActKey` of the frame, is the one thing to press. Other acts are the
   plain `GlossButton` of pearl, the least of them `GlossButton.text`. An open dialog counts as a page.
   *Check: at most one green key can be seen at a time.*
2. **Side by side alike.** Keys side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no key of a pair breaks into two lines.*
3. **Raised, sunk or printed.** What is pressed stands up, what holds something is pressed into the glaze (`GlossWell`, a
   field, a tube), words are printed on it. *Check: point at each thing and say which of the three it is.*
4. **Green is full.** Jade gel fills what is done, on or to be pressed: a tube, a switch, the key. Words are never green.
   *Check: every green place is one of the three.*
5. **Rows lie in a well.** One `GlossWell` holds the rows of a list, each a `GlossListTile`; a `GlossCard` holds one subject.
   Neither stands in the other. *Check: no `GlossCard` in a `GlossWell`, no `GlossWell` in a `GlossCard`.*
6. **The light comes from above.** Highlights, shadows and the page's glaze come from the parts and the theme.
   *Check: no `BoxShadow` and no `LinearGradient` in the code.*
7. **Figures by their thing.** A figure stands in the `GlossGauge` or beside the `GlossMeter` it belongs to, with its unit.
   *Check: no figure without a word that says what it is.*
8. **The type of the label.** `theme.textTheme.title` for a card's name, `theme.textTheme.body` to read,
   `theme.textTheme.secondary` for a second line. *Check: no `TextStyle`, no capitals typed in the code.*
9. **Its own distances.** `GlossSpacing.large` between pieces on a phone, `GlossSpacing.extraLarge` between columns,
   `GlossSpacing.regular` inside a card. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or
   `Column`.*

## Never

- No flat coloured block and no thin outline as a button: a key is glazed.
- No picture or pattern behind the parts: the porcelain is plain.
- No second colour of gel for decoration: ruby is for what is lost, amber for a warning.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

GlossTheme.of(context)

## App in the test

## More parts

### Page
- GlossApp: The app itself: theme, dark theme, porcelain, toasts, page motion.
- GlossScreen: Every page: its bar, its scrolling body, its footer.
- GlossPageRoute: Pushes a page.
- GlossBrand: The app's name at the head of its places.
- GlossActKey: The one act of an app, in its GlossAppShell.

### Forms
- GlossForm: The fields of a form, checked together.
- GlossTextFormField: A field with its name, checked by its form.
- GlossHoldToConfirm: A key that has to be held, for a step that should never happen by accident.

### Over the page
- showGlossDialog: Shows a dialog and gives back its answer.
- GlossDialogAction: A key at the foot of a GlossDialog.
