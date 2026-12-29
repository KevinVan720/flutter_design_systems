import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPalette, RawPlatformScope;

import 'scene.dart';

// Off glass (GlassSettings.glass) a button has Apple's own face, `.bordered` or `.borderedProminent`, as SwiftUI draws it on iOS 27.2 and
// SwiftUI and AppKit on macOS 27.3: opaque where Apple's grey lets the page through, and as deep as Apple's, deeper only for more
// contrast. With Reduce Transparency alone, on glass, it keeps the face it had.
void main() {
  SceneBinding.instance;

  const white = Color(0xFFFFFFFF);

  Widget page(
    Widget button, {
    Brightness brightness = Brightness.light,
    Color ground = const Color(0xFFFF0000),
    TargetPlatform platform = TargetPlatform.iOS,
    bool contrast = false,
    bool? dense,
    bool glass = false,
  }) => RawPlatformScope(
    platform: platform,
    child: stage(
      GlassSettings(glass: glass, child: button),
      color: ground,
      brightness: brightness,
      contrast: contrast,
      dense: dense,
    ),
  );

  Widget open({Color? tint, bool on = true}) => GlassButton(
    onPressed: on ? () {} : null,
    tint: tint,
    child: const Text('Open'),
  );

  // The face 4 points in from its start, halfway down, and its words; at rest, or held down.
  Future<({List<int> face, Color words})> look(
    WidgetTester t,
    Widget page, {
    bool held = false,
  }) async {
    await t.pumpWidget(page);
    await t.pumpAndSettle();
    final glass = find.descendant(
      of: find.byType(GlassButton),
      matching: find.byType(Glass),
    );
    TestGesture? finger;
    if (held) {
      finger = await t.startGesture(t.getCenter(glass));
      await t.pump(const Duration(milliseconds: 200));
    }
    final seen = await see(t),
        words = t
            .widget<RichText>(
              find.descendant(
                of: find.byType(GlassButton),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!
            .color!,
        face = seen.colour(t.getRect(glass).centerLeft + const Offset(4, 0));
    await finger?.up();
    await t.pumpAndSettle();
    return (face: face, words: words);
  }

  List<int> rgb(Color c) => [
    (c.r * 255).round(),
    (c.g * 255).round(),
    (c.b * 255).round(),
  ];

  // Within a level of [expected] in each of red, green and blue.
  Matcher near(List<int> expected) => predicate<List<int>>(
    (seen) =>
        [for (var i = 0; i < 3; i++) (seen[i] - expected[i]).abs()]
            .every((d) => d <= 1),
    'within a level of $expected',
  );

  testWidgets(
    "on an iPhone a plain button off glass is Apple's bordered grey, opaque over any page, its words in the accent",
    (t) async {
      await ready(t);
      for (final (brightness, grey, accent) in [
        (Brightness.light, [233, 233, 235], const Color(0xFF0088FF)),
        (Brightness.dark, [38, 38, 41], const Color(0xFF0091FF)),
      ]) {
        for (final ground in const [
          Color(0xFFFF0000),
          Color(0xFF00FF00),
          Color(0xFF000000),
          Color(0xFFFFFFFF),
        ]) {
          final seen = await look(
            t,
            page(open(), brightness: brightness, ground: ground),
          );
          final reason = '${brightness.name} over $ground';
          expect(seen.face, near(grey), reason: reason);
          expect(seen.words, accent, reason: reason);
        }
      }
    },
  );

  testWidgets(
    'in a colour of its own it is that colour, opaque and as deep as it is, with white words; deeper only for more contrast',
    (t) async {
      await ready(t);
      for (final tint in const [
        Color(0xFF0088FF),
        Color(0xFF34C759),
        Color(0xFFFF383C),
      ]) {
        final seen = await look(t, page(open(tint: tint)));
        expect(seen.face, near(rgb(tint)), reason: '$tint');
        expect(seen.words, white, reason: '$tint');
      }
      final strong = await look(t, page(open(), contrast: true));
      expect(strong.words, const Color(0xFF1E6EF4));
      final green = await look(
        t,
        page(open(tint: const Color(0xFF34C759)), contrast: true),
      );
      expect(green.face, isNot(near([52, 199, 89])));
      expect(
        RawPalette.contrastRatio(
          Color.fromARGB(255, green.face[0], green.face[1], green.face[2]),
          white,
        ),
        greaterThanOrEqualTo(4.4),
      );
    },
  );

  testWidgets("held, an iPhone's goes lighter as Apple's does, words and all", (
    t,
  ) async {
    await ready(t);
    for (final (button, brightness, face, words) in [
      (open(), Brightness.light, [239, 239, 240], [60, 162, 251]),
      (open(), Brightness.dark, [49, 49, 52], [25, 156, 255]),
      (
        open(tint: const Color(0xFF0088FF)),
        Brightness.light,
        [64, 166, 255],
        [207, 233, 255],
      ),
      (
        open(tint: const Color(0xFF0091FF)),
        Brightness.dark,
        [51, 167, 255],
        [204, 233, 255],
      ),
    ]) {
      final seen = await look(
        t,
        page(button, brightness: brightness),
        held: true,
      );
      final reason = '${brightness.name} ${(button as GlassButton).tint}';
      expect(seen.face, near(face), reason: reason);
      expect(rgb(seen.words), near(words), reason: reason);
    }
  });

  testWidgets(
    "off, an iPhone's is the grey with grey words, in a colour of its own too",
    (t) async {
      await ready(t);
      for (final tint in const [null, Color(0xFF0088FF)]) {
        final light = await look(t, page(open(tint: tint, on: false))),
            dark = await look(
              t,
              page(open(tint: tint, on: false), brightness: Brightness.dark),
            );
        expect(light.face, near([233, 233, 235]), reason: '$tint');
        expect(rgb(light.words), near([194, 194, 197]), reason: '$tint');
        expect(dark.face, near([38, 38, 41]), reason: '$tint');
        expect(rgb(dark.words), near([82, 82, 87]), reason: '$tint');
      }
    },
  );

  testWidgets(
    "on a Mac it is AppKit's push button: a grey of 235 in the light and 48 in the dark under near black and near white, a tenth darker or lighter held",
    (t) async {
      await ready(t);
      const mac = TargetPlatform.macOS;
      for (final (brightness, grey, words, held, off, offWords) in [
        (
          Brightness.light,
          [235, 235, 235],
          const Color(0xD9000000),
          [212, 212, 212],
          [245, 245, 245],
          const Color(0x40000000),
        ),
        (
          Brightness.dark,
          [48, 48, 48],
          const Color(0xD9FFFFFF),
          [69, 69, 69],
          [38, 38, 38],
          const Color(0x40FFFFFF),
        ),
      ]) {
        final reason = brightness.name;
        final rest = await look(
          t,
          page(open(), platform: mac, brightness: brightness),
        );
        expect(rest.face, near(grey), reason: reason);
        expect(rest.words, isSameColorAs(words), reason: reason);
        final down = await look(
          t,
          page(open(), platform: mac, brightness: brightness),
          held: true,
        );
        expect(down.face, near(held), reason: reason);
        final gone = await look(
          t,
          page(open(on: false), platform: mac, brightness: brightness),
        );
        expect(gone.face, near(off), reason: reason);
        expect(gone.words, isSameColorAs(offWords), reason: reason);
      }
      const blue = Color(0xFF0088FF);
      final prominent = await look(t, page(open(tint: blue), platform: mac)),
          held = await look(
            t,
            page(open(tint: blue), platform: mac),
            held: true,
          ),
          off = await look(t, page(open(tint: blue, on: false), platform: mac));
      expect(prominent.face, near([0, 136, 255]));
      expect(prominent.words, white);
      expect(held.face, near([0, 122, 230]));
      expect(off.face, near([79, 173, 255]));
      expect(off.words, isSameColorAs(const Color(0x80FFFFFF)));
    },
  );

  testWidgets(
    "on a Mac's page it is as high as Apple's and has its corners, the large one round ends; on glass it stays as it is",
    (t) async {
      await ready(t);
      const mac = TargetPlatform.macOS;
      Glass glass() => t.widget<Glass>(
        find.descendant(
          of: find.byType(GlassButton),
          matching: find.byType(Glass),
        ),
      );
      double high() => t
          .getSize(
            find.descendant(
              of: find.byType(GlassButton),
              matching: find.byType(Glass),
            ),
          )
          .height;
      for (final (size, flat, corner, on) in [
        (GlassButtonSize.small, 20.0, 5.0, 24.0),
        (GlassButtonSize.medium, 24.0, 6.0, 28.0),
        (GlassButtonSize.large, 28.0, null, 36.0),
      ]) {
        final button = GlassButton(
          onPressed: () {},
          size: size,
          child: const Text('Open'),
        );
        await t.pumpWidget(page(button, platform: mac));
        await t.pumpAndSettle();
        expect(high(), flat);
        expect(glass().shape.radius, corner);
        await t.pumpWidget(page(button, platform: mac, glass: true));
        await t.pumpAndSettle();
        expect(high(), on);
        expect(glass().shape, const GlassShape.capsule());
      }
      // An outline of the app's own stays, and so do an iPhone's round ends and heights.
      await t.pumpWidget(
        page(
          GlassButton(
            onPressed: () {},
            shape: const GlassShape.rounded(9),
            child: const Text('Open'),
          ),
          platform: mac,
        ),
      );
      await t.pumpAndSettle();
      expect(glass().shape, const GlassShape.rounded(9));
      await t.pumpWidget(page(open(), glass: true));
      await t.pumpAndSettle();
      final phone = high();
      await t.pumpWidget(page(open()));
      await t.pumpAndSettle();
      expect(high(), phone);
      expect(glass().shape, const GlassShape.capsule());
    },
  );

  testWidgets(
    "a round one is drawn as large as Apple's in the room it takes, and answers all over that room",
    (t) async {
      await ready(t);
      for (final (platform, room, across, sign) in [
        (TargetPlatform.iOS, 44.0, 34.7, 20.0),
        (TargetPlatform.macOS, 36.0, 24.0, 15.5),
      ]) {
        var presses = 0;
        Widget round({double? diameter}) => GlassButton.round(
          onPressed: () => presses++,
          diameter: diameter,
          semanticLabel: 'Favourite',
          icon: const Icon(IconData(0x2605)),
        );
        final glass = find.descendant(
          of: find.byType(GlassButton),
          matching: find.byType(Glass),
        );
        await t.pumpWidget(page(round(), platform: platform));
        await t.pumpAndSettle();
        expect(t.getSize(find.byType(GlassButton)), Size.square(room));
        expect(t.getSize(glass).width, closeTo(across, .01));
        expect(t.getSize(glass).height, closeTo(across, .01));
        expect(t.getCenter(glass), t.getCenter(find.byType(GlassButton)));
        expect(IconTheme.of(t.element(find.byType(Icon))).size, sign);
        await t.tapAt(
          t.getRect(find.byType(GlassButton)).centerLeft + const Offset(2, 0),
        );
        await t.pumpAndSettle();
        expect(presses, 1);
        // An app's own diameter is drawn as it is, and on glass it fills its room.
        await t.pumpWidget(page(round(diameter: 60), platform: platform));
        await t.pumpAndSettle();
        expect(t.getSize(glass), const Size.square(60));
        await t.pumpWidget(page(round(), platform: platform, glass: true));
        await t.pumpAndSettle();
        expect(t.getSize(glass), Size.square(room));
      }
    },
  );

  testWidgets(
    "on a card, a list's card, a page of the app's colour and a sidebar it is the grey Apple's makes there, opaque all the same",
    (t) async {
      await ready(t);
      const ios = TargetPlatform.iOS, mac = TargetPlatform.macOS;
      const light = Brightness.light, dark = Brightness.dark;
      final padded = Padding(padding: const EdgeInsets.all(12), child: open());
      Widget list(Widget child) =>
          SizedBox(width: 300, child: GlassListSection(children: [child]));
      for (final (name, where, platform, brightness, face) in [
        ('card', GlassCard(child: open()), ios, light, [233, 233, 235]),
        ('card', GlassCard(child: open()), ios, dark, [57, 57, 61]),
        ('row', list(padded), ios, dark, [57, 57, 61]),
        ('card', GlassCard(child: open()), mac, dark, [54, 54, 54]),
        (
          'grouped page',
          GlassHost(
            pageColor: const Color(0xFFF2F2F7),
            child: Center(child: open()),
          ),
          ios,
          light,
          [222, 222, 228],
        ),
        (
          'inspector',
          SizedBox(
            width: 600,
            height: 400,
            // As wide as a window that has room for a column.
            child: MediaQuery(
              data: const MediaQueryData(size: Size(800, 600)),
              child: Overlay.wrap(
                child: GlassInspector(
                  open: true,
                  onOpenChanged: (_) {},
                  semanticLabel: 'About',
                  inspector: Center(child: open()),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
          mac,
          light,
          [210, 215, 219],
        ),
        // A page neither light nor dark leaves the grey as it is.
        (
          'blue page',
          GlassHost(
            pageColor: const Color(0xFF0060C0),
            child: Center(child: open()),
          ),
          ios,
          light,
          [233, 233, 235],
        ),
        (
          'page without a colour',
          GlassHost(child: Center(child: open())),
          mac,
          dark,
          [48, 48, 48],
        ),
      ]) {
        final seen = await look(
          t,
          page(where, platform: platform, brightness: brightness),
        );
        expect(
          seen.face,
          near(face),
          reason: '$name ${platform.name} ${brightness.name}',
        );
      }
    },
  );

  testWidgets(
    "held with a mouse on a Mac it is as deep as Apple's, with nothing of the pointer's shade over it",
    (t) async {
      await ready(t);
      for (final (brightness, rest, held) in [
        (Brightness.light, [235, 235, 235], [212, 212, 212]),
        (Brightness.dark, [48, 48, 48], [69, 69, 69]),
      ]) {
        await t.pumpWidget(
          page(open(), platform: TargetPlatform.macOS, brightness: brightness),
        );
        await t.pumpAndSettle();
        final glass = find.descendant(
              of: find.byType(GlassButton),
              matching: find.byType(Glass),
            ),
            at = t.getRect(glass).centerLeft + const Offset(4, 0);
        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(t.getCenter(glass));
        await t.pumpAndSettle();
        expect((await see(t)).colour(at), isNot(near(rest)));
        await mouse.down(t.getCenter(glass));
        await t.pumpAndSettle();
        expect((await see(t)).colour(at), near(held), reason: brightness.name);
        await mouse.up();
        await mouse.removePointer();
        await t.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'with Reduce Transparency alone, on glass, it keeps the face it had',
    (t) async {
      await ready(t);
      final seen = await look(t, page(open(), glass: true, dense: true));
      expect(seen.face, isNot(near([233, 233, 235])));
      expect(seen.words, const Color(0xFF000000));
    },
  );

  for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
    testWidgets(
      "on a sheet's and a popover's glass a grey one lets it through as Apple's does: a step darker than the glass in the light, lighter in the dark, ${platform.name}",
      (t) async {
        const size = Size(440, 600);
        for (final brightness in Brightness.values) {
          for (final popover in [false, true]) {
            for (final on in [true, false]) {
              await ready(t, size: size);
              await t.pumpWidget(const SizedBox());
              final plain = Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: GlassSettings(glass: false, child: open(on: on)),
                ),
              );
              await t.pumpWidget(
                RawPlatformScope(
                  platform: platform,
                  child: GlassApp(
                    brightness: brightness,
                    debugShowCheckedModeBanner: false,
                    home: Center(
                      child: popover
                          ? GlassPopover(
                              open: true,
                              onOpenChanged: (_) {},
                              content: (_) => plain,
                              child: const Text('Ask'),
                            )
                          : Builder(
                              builder: (context) => GestureDetector(
                                onTap: () => showGlassSheet<void>(
                                  context,
                                  builder: (_) =>
                                      SizedBox(height: 300, child: plain),
                                ),
                                child: const Text('Ask'),
                              ),
                            ),
                    ),
                  ),
                ),
              );
              if (!popover) await t.tap(find.text('Ask'));
              await t.pumpAndSettle();
              final face = t.getRect(
                    find.descendant(
                      of: find.ancestor(
                        of: find.text('Open'),
                        matching: find.byType(GlassButton),
                      ),
                      matching: find.byType(Glass),
                    ),
                  ),
                  seen = await see(t),
                  beside = seen.colour(face.centerLeft - const Offset(12, 0)),
                  drawn = seen.colour(face.centerLeft + const Offset(4, 0));
              final dark = brightness == Brightness.dark,
                  mac = platform == TargetPlatform.macOS;
              final (share, ink) = mac
                  ? (!on ? (dark ? .036 : .039) : .078, dark ? 255.0 : 0.0)
                  : (dark ? .32 : .16, 124.0);
              for (var i = 0; i < 3; i++) {
                expect(
                  drawn[i],
                  closeTo(beside[i] * (1 - share) + ink * share, 5),
                  reason:
                      '${brightness.name}, a popover: $popover, on: $on: $drawn beside $beside',
                );
              }
              expect(
                (drawn[1] - beside[1]).abs(),
                greaterThan(on ? 9 : 4),
                reason:
                    '${brightness.name}, a popover: $popover, on: $on: $drawn beside $beside',
              );
            }
          }
        }
      },
    );
  }
}
