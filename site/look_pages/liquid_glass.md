The page itself is still and opaque, and only what controls it is glass. It suits an app that should feel at home on a new iPhone, with pictures, maps or lists under its bars.

## The glass

- `Glass` is one piece: clear or not, a capsule or a rounded rectangle, light or dark, tinted. With a `GlassTouch` it answers a finger.
- In a `GlassGroup` pieces flow together when they come close. Those with the same `union` are drawn as one.
- `GlassUnfold` opens out of a button, as `GlassMenu` does.
- `DefaultGlassTextTone` gives text on glass a first, second or third strength that can be read over any page.

Glass shows what was painted before it, so there has to be something opaque under it. `GlassApp` paints a page colour; give a page another one with `GlassPageRoute(pageColor:)` or `GlassPage`.

A new piece can come out of another one and go back into it. Name that one's key in `from`:

```dart
GlassGroup(
  child: Stack(
    children: [
      GlassButton.round(
        key: const ValueKey('new list'),
        shown: !composing,
        semanticLabel: 'New list',
        icon: const Icon(Symbols.edit),
        onPressed: () => setState(() => composing = true),
      ),
      Glass(
        from: const ValueKey('new list'),
        shown: composing,
        shape: const GlassShape.rounded(24),
        child: NewList(onDone: () => setState(() => composing = false)),
      ),
    ],
  ),
)
```

Glass is light or dark as the device is, whatever the app's own theme says. If an app is always dark or lets people choose, give that to `brightness` on `GlassApp` or `GlassHost`.

## Corners that follow a card

`GlassShape.concentric` gives glass, a button or a card corners that run along those of the card it is in, and `GlassConcentricClip` cuts a picture to them:

```dart
GlassCard(
  padding: const EdgeInsets.all(8),
  child: Column(
    spacing: 8,
    children: [
      GlassConcentricClip(child: Image.asset('assets/ridge.jpg')),
      GlassButton(
        shape: const GlassShape.concentric(minimum: 8),
        onPressed: () {},
        child: const Text('Directions'),
      ),
    ],
  ),
)
```

`GlassContainerShape` lets them follow a box of your own.

## Change the colours

What is chosen, a slider's line, the chosen tab and the focus ring have the accent colour, blue at first:

```dart
GlassApp(accent: GlassAccent.from(const Color(0xFF6155F5)), home: const Home())
```

Choose one that stands out against white and, in dark mode, against black. `tint` colours one component, for the one thing that matters most. Its text is white, so on a bright colour give it a dark `color`:

```dart
GlassButton(
  tint: const Color(0xFFFFCC00),
  color: const Color(0xFF000000),
  onPressed: () {},
  child: const Text('Add to trip'),
)
```

## Change the glass

`GlassStyle.standard` is Apple's glass. `GlassStyle.ice` is milky and stays where it is under a finger, and `GlassStyle.soapBubble` is thin and clear, with colours along its edge while it is pressed:

```dart
GlassApp(style: GlassStyle.ice, home: const Home())
```

A style of your own says how the glass blurs and bends the page (`GlassOptics`) and how it moves under a finger (`GlassFeel`):

```dart
const lens = GlassStyle(
  optics: GlassOptics(frost: .4, thickness: 2),
  feel: GlassFeel(bounciness: 0),
);
```

`tintAmount` makes all glass clearer or milkier, from -1 to 1, as the slider in Apple's settings does. No device tells an app where that slider is, so offer one of your own to follow it:

```dart
GlassApp(tintAmount: -.5, home: const Home())
```

`GlassSettings` sets the style, the tint or no glass at all for what is inside it:

```dart
GlassSettings(glass: false, child: GlassTabBar(index: tab, onChanged: choose, tabs: tabs))
```

## Phone and desktop

On a phone and a tablet controls have a finger's sizes. On macOS, Windows and Linux, and in a browser there, they have a Mac's sizes and menus. `GlassSizes.touch` and `GlassSizes.desktop` choose for the app or a part of it:

```dart
// A finger's sizes everywhere, as for a touch screen on a counter.
GlassSizes.touch(child: GlassApp(home: const Home()))
```

`GlassSizes.isDesktopOf(context)` tells your own widgets which it is.

## Ask a question

`showGlassSheet`, `showGlassAlert` and `showGlassMenu` open from code. A sheet and an alert give back the answer:

```dart
final delete = await showGlassAlert(
  context,
  title: 'Delete this walk?',
  actions: [
    GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
    GlassAlertAction(label: 'Delete', isDestructiveAction: true, value: true, onPressed: () {}),
  ],
);
if (delete == true) walks.remove(walk);
```

## Speed

An iPhone Air draws 119 to 120 frames a second in everything we tried, and a Pixel 10 102 to 117. When the page is painted again, all glass over it blurs again. So:

- Give the colour of your pages to `GlassApp.pageColor`. A filled `GlassTextField` is much cheaper then.
- Take the glass off a search field that scrolls with the page, with `GlassSettings(glass: false)`.
- Put what repaints often, such as a counter, in a `RepaintBoundary`.
- Move things with a `Transform` rather than changing their size.
- Use plain rows in a long list, and a `GlassSliverListSection` from about 200 rows on.

## On the web

Build with WebAssembly. Without it a browser draws glass as a plain colour, as it would be too slow:

```sh
flutter run -d chrome --wasm
flutter build web --wasm
```

Safari takes that build only when the app asks for it, in `web/flutter_bootstrap.js`:

```js
{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: { wasmAllowList: { webkit: true, gecko: true } },
});
```

This line in the `<head>` of `web/index.html` keeps a phone's browser from turning the page grey at a tap:

```html
<style>html{-webkit-tap-highlight-color:transparent}</style>
```

The first visit takes up to two seconds longer, while the browser prepares the glass.

These headers make Firefox up to twice as fast. Use them with Flutter 3.50 or later. The page can then only show pictures from other sites that allow it:

```
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Embedder-Policy: require-corp
```

## Your own boxes and gradients on the web

An iPhone's browser stops for up to a fifth of a second when it first draws a gradient, and again for each new way in which one is cut. A box with an iPhone's corners, and a picture cut to it, it paints on the processor in every frame. These classes take the place of Flutter's, with the same parameters, and are drawn without either:

| Flutter's | In its place |
|---|---|
| `LinearGradient`, `RadialGradient`, `SweepGradient` | `GlassLinearGradient`, `GlassRadialGradient`, `GlassSweepGradient` |
| `RoundedSuperellipseBorder` | `GlassRoundedSuperellipseBorder` |
| `ClipRSuperellipse` | `GlassClipRSuperellipse` |

```dart
DecoratedBox(
  decoration: const ShapeDecoration(
    shape: GlassRoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(26))),
    gradient: GlassLinearGradient(colors: [Color(0xFF3478F6), Color(0xFFFFB35C)]),
  ),
  child: GlassClipRSuperellipse(
    borderRadius: const BorderRadius.all(Radius.circular(26)),
    child: Image.asset('assets/ridge.jpg'),
  ),
)
```

In an app for a phone or a desktop they are Flutter's own. In a browser:

- `GlassClipRSuperellipse` cuts plain round corners. On a card that is less than half a point off.
- Don't cut along the border, as `ClipPath.shape`, the `clipBehavior` of a `Container` and the `image` of a `ShapeDecoration` do. The processor paints that again.
- A gradient of more than 64 colours is Flutter's own.
- `RoundedSuperellipseBorder` puts a gradient in the wrong place, as of Flutter 3.50, and often only one of its colours shows. In a `GlassRoundedSuperellipseBorder` it lies where it should.

## The round corners of an iPhone's screen

A page has the screen's round corners while it moves in or out. On Android that works by itself. On an iPhone, from iOS 26, the app has to ask for them. At the end of `didInitializeImplicitFlutterEngine` in `ios/Runner/AppDelegate.swift`:

```swift
FlutterMethodChannel(
  name: "screen", binaryMessenger: engineBridge.applicationRegistrar.messenger()
).setMethodCallHandler { _, result in result(screenCorners()) }
```

Outside the class:

```swift
/// The radius of the screen's corners; 0 before iOS 26.
func screenCorners() -> Double {
  guard #available(iOS 26, *),
    let window = UIApplication.shared.connectedScenes
      .compactMap({ ($0 as? UIWindowScene)?.keyWindow }).first
  else { return 0 }
  let view = UIView(frame: window.bounds)
  view.cornerConfiguration = .corners(radius: .containerConcentric())
  window.addSubview(view)
  window.layoutIfNeeded()
  defer { view.removeFromSuperview() }
  return Double(view.effectiveRadius(corner: .topLeft))
}
```

In `main.dart`:

```dart
final corners = ValueNotifier<double>(0);

void main() {
  runApp(
    ValueListenableBuilder(
      valueListenable: corners,
      builder: (context, radius, _) => GlassApp(
        builder: (context, child) => radius == 0
            ? child!
            : MediaQuery(
                data: MediaQuery.of(context).applyDisplayCornerRadii(BorderRadius.circular(radius)),
                child: child!,
              ),
        home: const Home(),
      ),
    ),
  );
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) askForCorners();
}

Future<void> askForCorners() async {
  await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
  corners.value = await const MethodChannel('screen').invokeMethod<double>('corners') ?? 0;
}
```

## What it can't do

- Glass doesn't see a map, a web view or another native view, and is opaque over them.
- It isn't told of a video's new frames. Paint the video again in every frame while it plays:

```dart
// _frames is an AnimationController of a second: repeat() it while the video plays, stop() it when the video does.
RepaintBoundary(
  child: CustomPaint(painter: EveryFrame(_frames), child: VideoPlayer(video)),
)

class EveryFrame extends CustomPainter {
  const EveryFrame(Listenable frames) : super(repaint: frames);

  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(EveryFrame old) => false;
}
```

- Clear glass doesn't get darker under white text. Over a bright picture put a dark layer between them, black at 35 percent.
- Glass sees the page, not other glass.
- A `FadeTransition` round text on glass makes it plain grey for as long as it runs. Fade it with `DefaultGlassTextTone.opacity`.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`, and a `GlassSegmentedControl` that changes the page `tabs: true`.
- The glass follows Reduce Transparency, Increase Contrast and Reduce Motion. `GlassScope.reduceTransparencyOf` and `GlassScope.highContrastOf` tell your own colours. Android has no such setting for transparency.
- In dark mode keep what is under the glass dark, or text on it is hard to read.
