# backlit_ui

Flutter controls lit from behind. What you press is a panel in front of a wall with a lamp behind it, and its light falls
on the wall round it. What you fill, such as a field, a slider or a checkbox, is an opening in the wall with the light
inside. A press pushes the panel to the wall, so its light gets narrow and bright.

## Install

```sh
flutter pub add backlit_ui
```

The typeface, Hanken Grotesk, comes with the package.

## A first app

```dart
import 'package:backlit_ui/backlit_ui.dart';

void main() => runApp(
  BacklitApp(
    title: 'Hello',
    theme: BacklitThemeData.light(),
    darkTheme: BacklitThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: BacklitButton.primary(
          onPressed: () => showBacklitToast(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## The lamps

Every light has two lamps, one above and one below. `BacklitLamps.daylight` is warm above and cool below; `ember`,
`reef` and `moon` come with the package too, and `BacklitLamps` takes your own two colours:

```dart
BacklitThemeData.dark(lamps: BacklitLamps.reef)
```

## Turning the light down

`BacklitEffects` holds the light's levers: how much of it there is, how far panels hang from the wall, how far the light
reaches, how bright each lamp is, and what a pointer, a press and work in progress do to it. The same object goes in
three places, and the nearest one wins, value by value:

```dart
// The whole app.
BacklitThemeData.dark(effects: BacklitEffects.quiet)

// One kind of part.
BacklitThemeData.dark(switchStyle: BacklitEffects.plain.asStyle())

// One part.
BacklitButton.primary(
  style: const BacklitEffects(light: 0.5, reach: 0.7).asStyle(),
  onPressed: save,
  child: const Text('Save'),
)
```

`quiet` has less light and `plain` has none. Without light every state still reads: what is chosen lies on a
raised panel, the main action has a line round it, and what is wrong keeps its red. People who ask their system for more
contrast get those forms whatever the app sets.

## Using it well

- Leave most lamps off. Light says where you are, what the main action is and what runs.
- Give a page one `BacklitButton.primary` or `BacklitIconButton.primary`. It is the darkest thing on the page, and its
  lamp makes it the main one.
- Leave at least 12 between a lit piece and its neighbours: the light needs the room.
- Put sections on the wall itself. A `BacklitCard` is for the one thing that stands apart.

A page made by `BacklitApp` or `BacklitPageRoute` has its wall already, and so has every card, menu and dialog. For a
panel of your own that lit pieces stand on, use a `BacklitSurface` with `isWall`, or a `BacklitWall`.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.12.0.

## Licence

BSD 3-Clause. The typefaces (SIL Open Font License 1.1) carry their own licences; see
[THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
