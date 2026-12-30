One orange button does what a page is for, and lamps show what is on. It suits an app that controls or measures something, such as heating, a timer or a home.

## Change the colours

The plastic is a warm white and the accent orange. Take an accent of your own, and with `finish` another plastic:

```dart
ApplianceApp(
  theme: ApplianceThemeData.from(
    signal: const Color(0xFF1F6FA8),
    brightness: Brightness.light,
  ),
  darkTheme: ApplianceThemeData.from(
    signal: const Color(0xFF1F6FA8),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

For any other colour change `ApplianceColors.light` or `ApplianceColors.dark` with `copyWith`.

## Change the material

`ApplianceThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `texture` | The plastic: `ApplianceTexture(kind: ApplianceTextureKind.grain)`, `smooth`, `stipple`, `satin`, `ribbed` or `perforated`. |
| `moulding` | How far a button goes down, how wide the gaps are and how strong light and shade are. |
| `lamp` | The lamps: a dot, a pill, a ring, a square or a bar, their size and how far they glow. |
| `display` | The displays: `ApplianceDisplayKind.lcd`, `vfd`, whose numbers glow, or `eInk`. |
| `shapeScheme` | The corners. |
| `typeface` | Your own typeface. |
| `motion` | How things move. |

`density` on `ApplianceApp` makes controls lower. A `style` changes one component or, from the theme, all of its kind:

```dart
ApplianceButton(
  style: ApplianceButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component into your app and import `package:appliance_ui/appliance_parts.dart`, which has what it is drawn with.

## Build an app

`ApplianceScaffold` shows an app's main pages in a bar at the bottom of a phone, in a rail from 600 wide and in a panel at the side from 1024. With `ApplianceScaffold.branches` each keeps its own pages.

Each page is an `ApplianceScreen`: a top bar, the content, at most 1200 wide, and a `footer` for its main action. Its body scrolls by itself; give a form `maxWidth: 760`.

In an `ApplianceForm`, `ApplianceForm.submit(context)` checks every `ApplianceTextFormField`, shows each error under its field and moves the focus to the first.

Buttons don't change under a mouse, as a real one doesn't: the pointer shows what can be pressed.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A line of light round a control shows the focus. Tab and the arrow keys reach every control.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(applianceLoadFonts)`.
