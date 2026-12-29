---
look: northern_lights
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the northern_lights_ui package, the Northern Lights design system: which part to
  use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on northern_lights_ui or imports
  package:northern_lights_ui/northern_lights_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard,
  navigation or theme is to be made, changed or reviewed.
fontLoader: auroraLoadFonts
lists:
  AuroraTextTheme: theme.textTheme.body
  AuroraColors: theme.colors.inkMuted
  AuroraTone: AuroraTone.success
  AuroraIcons: AuroraIcon(AuroraIcons.add)
---

## Intro

Northern Lights is neutral grey pieces whose edges hold coloured light: it follows the pointer, spreads under a press, and
rises from the lower edge of what is chosen, running or in use. The rest of the page stays grey.

## Set up

```sh
flutter pub add northern_lights_ui
```

```dart
import 'dart:math' as math;

import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    title: 'Renders',
    debugShowCheckedModeBanner: false,
    theme: AuroraThemeData.light(),
    darkTheme: AuroraThemeData.dark(),
    home: const RendersPage(),
  ),
);
```

`AuroraApp` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no
other app widget around it. The light's colours are `lights:` on `AuroraThemeData.light` and `AuroraThemeData.dark`:
`AuroraLights.boreal` by itself, `AuroraLights.dusk`, `AuroraLights.fjord` and three more, or an `AuroraLights` of your
own. How much light there is, is `effects:` on both: `AuroraEffects.full` by itself, `AuroraEffects.quiet` for less.

Icons are `AuroraIcon(AuroraIcons.play)`.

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
            child: AuroraAppBar(title: Text(title), actions: actions),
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

class RendersPage extends StatefulWidget {
  const RendersPage({super.key});

  @override
  State<RendersPage> createState() => _RendersPageState();
}

class _RendersPageState extends State<RendersPage> {
  final waiting = [
    ('Night ferry', 'Two minutes, for the cinema'),
    ('Rooftops', 'Forty seconds, for phones'),
    ('Interview, uncut', 'An hour, for the archive'),
  ];

  bool running = true;
  String size = '4K';
  double power = .7;

  Future<void> _stop() async {
    final sure = await showAuroraDialog<bool>(
      context: context,
      builder: (context) => AuroraDialog(
        title: const Text('Stop this render?'),
        content: const Text('What is done so far is thrown away.'),
        actions: [
          AuroraButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Go on'),
          ),
          AuroraButton(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => running = false);
    showAuroraToast(context, const Text('The render has stopped'));
  }

  void _remove(int i) {
    final film = waiting[i];
    setState(() => waiting.removeAt(i));
    showAuroraToast(
      context,
      Text('${film.$1} is off the list'),
      actionLabel: const Text('Undo'),
      onAction: () => setState(() => waiting.insert(i, film)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final now = AuroraCard(
      running: running,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            running ? 'Rendering now' : 'Stands still',
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
          Text('Harbour, the long cut', style: theme.textTheme.headline),
          const AuroraProgressBar(value: .64, semanticLabel: 'Rendered'),
          Text('Scene 14 of 22, twelve minutes left', style: theme.textTheme.body),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: AuroraButton.primary(
                  icon: AuroraIcon(
                    running ? AuroraIcons.pause : AuroraIcons.play,
                  ),
                  onPressed: () => setState(() => running = !running),
                  child: Text(running ? 'Pause' : 'Go on'),
                ),
              ),
              Expanded(
                child: AuroraButton(
                  icon: const AuroraIcon(AuroraIcons.stop),
                  onPressed: running ? _stop : null,
                  child: const Text('Stop'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final settings = AuroraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('For the next one', style: theme.textTheme.heading),
          AuroraField(
            labelText: 'Size',
            child: AuroraSegmentedButton<String>(
              expanded: true,
              semanticLabel: 'Size',
              value: size,
              segments: const [
                AuroraSegment(value: 'HD', label: 'HD'),
                AuroraSegment(value: '4K', label: '4K'),
                AuroraSegment(value: '8K', label: '8K'),
              ],
              onChanged: (next) => setState(() => size = next),
            ),
          ),
          AuroraField(
            labelText: 'Power it may take',
            child: AuroraSlider(
              semanticLabel: 'Power it may take',
              value: power,
              onChanged: (next) => setState(() => power = next),
            ),
          ),
        ],
      ),
    );
    final list = AuroraListGroup(
      header: const Text('Waiting'),
      children: [
        if (waiting.isEmpty)
          const AuroraListTile(title: Text('Nothing waits')),
        for (final (i, (name, note)) in waiting.indexed)
          AuroraListTile(
            title: Text(name),
            subtitle: Text(note),
            trailing: AuroraIconButton.plain(
              icon: const AuroraIcon(AuroraIcons.close),
              semanticLabel: 'Take $name off the list',
              onPressed: () => _remove(i),
            ),
          ),
      ],
    );
    return AppPage(
      title: 'Renders',
      body: MediaQuery.sizeOf(context).width >= 1024
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20,
                    children: [now, settings],
                  ),
                ),
                Expanded(child: list),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [now, list, settings],
            ),
    );
  }
}
```

- Keep `AppPage` for every page of the app: the bar and the body stand on one margin at every width, and the bar keeps
  clear of the clock. A page without `AuroraScaffold` round it ends in a `SafeArea` with `top: false`, clear of the
  home bar.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- The act stands by what it acts on, as in the card above, or at the end of `AuroraAppBar`, in `actions:`. A form has
  its Save under the last field.
- Two to five main places: `AuroraScaffold.branches` with a page for each. It is a floating bar on a phone, a rail on a
  tablet and a column with names on a computer.
- Another page: `Navigator.of(context).push(AuroraPageRoute<void>(builder: (context) => const RendersPage()))`. The bar
  shows its way back by itself.
- A form is checked when it is sent: `AuroraTextField` takes a `validator:`, the fields stand in Flutter's `Form` with
  a `GlobalKey<FormState>` as its key, and the button calls `form.currentState!.validate()`. What is wrong then stands
  at its field.

## Choices

| What runs now (a timer, a render, a call) | `AuroraCard(running: true)`, one on a page, with words that say so | a coloured card, a glow of your own |
| Rows | `AuroraListGroup` with `AuroraListTile` | an `AuroraCard` with a `Column` of texts |
| A page of settings | `AuroraListGroup` for each subject, an `AuroraListTile` for each setting with an `AuroraSwitch` as `trailing:` | an `AuroraCard` for each setting |
| Fields of a form | `AuroraTextField` with its `labelText:`; any other control under a name in an `AuroraField` | a `Text` over a control |
| A state | `AuroraTag` with a word; `active: true` on `AuroraTag` for what goes on now | a coloured word |
| Other colours of light | `lights:` on `AuroraThemeData.light` and `AuroraThemeData.dark` | a colour on each part |

## Rules

Each rule has a way to check it.

1. **Light means something happens.** Colour is at the edge of what is chosen, running, in use or under a hand; the
   parts put it there. *Check: take away what is chosen and what runs; the page is grey but for its one main button.*
2. **Greys without a tint.** The page, the panels and the pieces take their greys from the theme. *Check: no
   `Color(0x`, no `Gradient`, no coloured icon.*
3. **One lit button.** `AuroraButton.primary` or `AuroraIconButton.primary` is the page's one act. Every other is an
   `AuroraButton`, or an `AuroraButton.text` for the least. Buttons side by side have one height and their words on one
   line. *Check: at most one can be seen; an open dialog counts as a page of its own.*
4. **One thing runs.** `running: true` belongs to one `AuroraCard`, and only while something runs in it; its colours
   drift. *Check: stop it; the card is as grey as the others.*
5. **Words beside the light.** What is lit says in words what it is, for people who see no light or have it off.
   *Check: read the page with `AuroraEffects.plain` in the theme; every state is still clear.*
6. **One panel, not two.** No `AuroraCard` stands in an `AuroraCard`, and an `AuroraListGroup` is a panel already.
   *Check: follow each panel down.*
7. **Text styles by role.** `theme.textTheme.headline` for the name of the one thing a page is about,
   `theme.textTheme.heading` for a panel's name, `theme.textTheme.body` to read, `theme.textTheme.secondary` for a
   note, `theme.textTheme.display` for a large figure. Second words take `theme.colors.inkMuted`. *Check: no
   `TextStyle(`. *
8. **Its own distances.** 20 between panels and round the page, 24 between two columns, 16 in a panel, 12 between
   buttons side by side. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.
   *
9. **A width for reading.** `AppPage` holds a page of several parts to 1200, and with 760 a form, settings or one list.
   *Check at 1440: no field is wider than 760, and no page of several parts is one narrow column beside an empty half.*

## Never

- No glow, no coloured shadow and no gradient of your own: light is in the edges of the parts.
- No picture of a sky behind the page: the ground is grey.
- No capitals for a heading: the type is large and quiet, and the light is what stands out.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

AuroraTheme.of(context)

## App in the test



## More parts

### Page
- AuroraApp: The app itself: the look in light and dark mode, page motion, toasts.
- AuroraPageRoute: Pushes a page.
- AuroraDestination: One place of the app shell.

### Light
- AuroraEffects: What the light does: how much of it, how deep, how high.
- AuroraLights: The colours of the light; six sets come with the package.
- AuroraSurface: Something of your own with light at its edge.
- AuroraIcon: An icon in thin round lines.

### Rows and forms
- AuroraField: Any control with its name over it and its help or error under it.
- AuroraDateField: A day typed in a form.
- AuroraHoldToConfirm: A button that fills with light while it is held, for what can't be undone.

### Over the page
- showAuroraDialog: Opens a dialog and waits for its answer.
- AuroraSheet: The panel of a bottom sheet: a title, its content, its buttons.
- AuroraSideSheet: The panel of a side sheet.
- AuroraContextMenu: Commands on a right click or a long press.
