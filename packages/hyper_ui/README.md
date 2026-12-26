# hyper_ui

Flutter controls in white groups on pale grey, with one blue for what is on and large, quiet titles that shrink into
the bar. A card sinks and tilts under a finger, a pill carries what is chosen, and dialogs rise from a phone's foot.

The look follows Xiaomi's HyperOS as closely as public material allows. The package is independent: it is neither made
nor endorsed by Xiaomi, and has none of its artwork, icons or typefaces.

## Install

```sh
flutter pub add hyper_ui
```

The typefaces come with the package: Reddit Sans, and Geist Mono for code.

## A first app

```dart
import 'package:hyper_ui/hyper_ui.dart';

void main() => runApp(
  HyperApp(
    title: 'Hello',
    home: CustomScrollView(
      slivers: [
        const HyperSliverAppBar(title: Text('Today')),
        SliverPadding(
          padding: const EdgeInsets.all(12),
          sliver: SliverToBoxAdapter(
            child: HyperCard(
              onTap: () {},
              child: const Text('Proof the studio map'),
            ),
          ),
        ),
      ],
    ),
  ),
);
```

`HyperApp` follows the system's light or dark look unless you give it a `brightness`.

## Making it yours

`HyperFeel` holds what you can turn: the accent, how round and how smooth the corners are, how a card gives way, how
much a press darkens and how deep the shadows are. The same object goes in three places, and the nearest one wins,
value by value:

```dart
// The whole app.
HyperThemeData.light(feel: const HyperFeel(accent: Color(0xFF12A05F)))

// One kind of part.
HyperThemeData.light(cardStyle: const HyperFeel(corners: 0.5).asStyle())

// One part.
HyperCard(
  style: const HyperFeel(give: HyperGive.sink).asStyle(),
  onTap: open,
  child: const Text('This week'),
)
```

The theme has three more settings: `bar` puts a phone's bar at its foot in place of floating (`HyperBarPlace.fixed`),
`density` brings the parts closer together, and `typeface` sets your own typeface.

## Phones and wide windows

`HyperScaffold` holds an app's places. On a phone they are a floating bar with the main action beside it. From 760
wide they are a list at the side, which can be put away; a small bar at the top takes its place then.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.12.0.

## Licence

BSD 3-Clause. The typefaces (SIL Open Font License 1.1) and the icons (Lucide, ISC; Phosphor, MIT) carry their own
licences; see [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
