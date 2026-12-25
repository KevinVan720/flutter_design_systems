# northern_lights_ui

Flutter controls in neutral greys whose edges hold coloured light. It shows under the pointer, along a press and round
what is working, and it rises from the lower edge of what is on, chosen or running. The rest of the page stays grey.

## Install

```sh
flutter pub add northern_lights_ui
```

The typeface, Albert Sans, comes with the package.

## A first app

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    title: 'Hello',
    theme: AuroraThemeData.light(),
    darkTheme: AuroraThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: AuroraButton.primary(
          onPressed: () => showAuroraToast(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## Turning the light down

`AuroraEffects` holds the light's levers: how much of it there is, how far it reaches in from the edge, how high it
rises, how it falls off, how fast it drifts, and the pale arc over a running panel. The same object goes in three
places, and the nearest one wins, value by value:

```dart
// The whole app.
AuroraThemeData.dark(effects: AuroraEffects.quiet)

// One kind of part.
AuroraThemeData.dark(switchStyle: AuroraEffects.plain.asStyle())

// One part.
AuroraButton.primary(
  style: const AuroraEffects(light: 0.5, rise: 0.7).asStyle(),
  onPressed: save,
  child: const Text('Save'),
)
```

`quiet` is about half the light, `line` keeps only the bright line on the edge, and `plain` has none. Without light
every state still reads: what is chosen has a brighter face, the main action a solid one, and what is wrong keeps its
red. People who ask their system for more contrast get those forms whatever the app sets.

Four sets of colours come with the package (`AuroraLights.boreal`, `storm`, `dusk` and `moon`); `AuroraLights` takes
your own.

## Using it well

- Give a page one `AuroraButton.primary` or `AuroraIconButton.primary`, for what the page is for: it is lit at rest, and
  a second one beside it takes the eye off both.
- Mark a panel `running` only while something runs in it. Its colours drift, and they rest when it is out of sight.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.12.0.

## Licence

BSD 3-Clause. The typeface (SIL Open Font License 1.1) carries its own licence; see
[THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
