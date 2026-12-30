The most important number of a page is large, and dots lead from a name to its amount. It suits an app with money or records, such as a budget, invoices or a reading list.

## Money

Every amount is written in the app's `currency`, a code such as `'USD'`, `'EUR'` or `'JPY'`, and in the reader's language.

## Change the colours

The paper is warm and the accent green. Give the paper, the text and the accent for light and for dark mode:

```dart
LedgerApp(
  currency: 'EUR',
  theme: LedgerThemeData.from(
    paper: const Color(0xFFF4F1EA),
    text: const Color(0xFF22252B),
    accent: const Color(0xFF2F5D8C),
    brightness: Brightness.light,
  ),
  darkTheme: LedgerThemeData.from(
    paper: const Color(0xFF17191D),
    text: const Color(0xFFECE8DF),
    accent: const Color(0xFF9CC3E6),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`LedgerThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `marks` | What makes the page an account book: its lines, dots and margins. |
| `density` | How tall buttons and rows are: `RawDensity.standard`, `comfortable` or `compact`, which a desktop has. |
| `typeface` | `LedgerTypeface(sans:, serif:, mono:)`, your own typefaces. |
| `shapeScheme` | The corners. |
| `glyphs` | Your own icons. |
| `motion` | How things move. `LedgerMotion.off` stops it. |
| `components` | A style for every component of one kind. |

A component's own `style` changes that one:

```dart
LedgerButton(
  const Text('Export'),
  style: const LedgerStyle(
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 24),
    ),
  ),
  onPressed: export,
)
```

To change more, copy a component into your app and import `package:ledger_ui/ledger_parts.dart`, which has what it is drawn with.

## Build an app

`LedgerAppShell` shows an app's main pages in a bar at the bottom of a phone, in a rail from 600 wide and in a bar at the side from 1024. With `LedgerAppShell.branches` each keeps its own pages.

Each page is a `LedgerScreen`: a top bar, the content and a `footer` for its buttons. Its body scrolls by itself. It is as wide as the window, so hold a page to 1200 with a `ConstrainedBox`. A form is a `LedgerScreen.form`, at most 640 wide.

A `LedgerSection` has a heading over `LedgerRows`.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A ring round the control shows the focus. Tab and the arrow keys reach every control.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(ledgerLoadFonts)`.
