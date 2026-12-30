One key has another colour, as Enter has on a keyboard, and it is the one to press. It suits an app with a few actions that people repeat, such as a counter, a calculator or a remote control.

## Change the colours

`accent` is the coloured key and `alpha` the plain ones; `modifier` and `background` change the darker keys and the case:

```dart
KeycapApp(
  theme: KeycapThemeData.from(
    accent: const Color(0xFF0E7C86),
    alpha: const Color(0xFFE6F1F3),
    brightness: Brightness.light,
  ),
  darkTheme: KeycapThemeData.from(
    accent: const Color(0xFF0E7C86),
    alpha: const Color(0xFFE6F1F3),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the keys

`KeycapThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `profile` | The shape of a key: its sides and its top. |
| `strength` | How much of a key shows: `KeycapStrength.full`, `half` or `low`, for rows of small keys. |
| `legend` | Where a label is: `KeycapLegendPlacement.centred`, `topStart` or `bottomStart`. |
| `finish` | The plastic: `KeycapFinish.smooth`, `pbt` with a fine grain, or `abs` with a shine. |
| `backlight` | What shines: the accent key in dark mode, every key, every label or nothing. |
| `wellDepth` | How deep fields and lists are in the case. |
| `tabTray` | Whether tabs share one recess and only the chosen one is a key. |
| `sockets` | Whether a key on a card is in a recess of its own. |
| `shapeScheme` | The corners. |
| `glyphs` | Your own icons. |
| `motion` | How things move. |

Keys side by side take the `strength` of the strongest one. `KeycapKeyLine` does that for a row of your own.

`density` makes keys lower: `RawDensity.comfortable` or `compact`. A `style` changes one component or, from the theme, all of its kind:

```dart
KeycapButton(
  style: KeycapButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component into your app and import `package:keycap_ui/keycap_parts.dart`, which has what it is drawn with.

## Choose the key

`KeycapButton.accent` is for the main action of a page, `KeycapButton` for others and `KeycapButton.modifier` for the less important. `KeycapButton.text` is a label without a key.

Keys don't change under a mouse, as real ones don't: the pointer shows what can be pressed.

## Build an app

`KeycapScaffold` shows an app's main pages in a row of keys at the bottom of a phone, in a rail from 600 wide and in a column at the side from 1024. With `KeycapScaffold.branches` each keeps its own pages.

Each page is a `KeycapScreen`: a top bar, the content and a `footer` for its main action. It is at most 1040 wide; give a page with two columns `maxWidth: 1200` and a form 760. Its body scrolls by itself.

Fields take part in a `RawForm`, whose `submit()` checks them and shows each error under its field.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A light under the key, or inside a field, shows the focus. Tab and the arrow keys reach every control.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(keycapLoadFonts)`.
