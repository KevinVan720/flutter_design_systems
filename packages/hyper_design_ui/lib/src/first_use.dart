import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'face/face.dart';
import 'face/fading.dart';
import 'face/light.dart';
import 'face/outline.dart';
import 'face/scene.dart';
import 'face/surface.dart';
import 'parts/app_bar.dart';
import 'parts/common.dart';
import 'parts/select.dart';
import 'theme/feel.dart';
import 'theme/glass.dart';
import 'theme/theme.dart';

// Not exported.

/// Draws each kind of glass once, too faint to be seen, after the first
/// picture stands, so that the first swipe doesn't wait for it.
class HyperFirstUse extends StatefulWidget {
  /// Draws them over [child].
  const HyperFirstUse({super.key, required this.child});

  /// The app.
  final Widget child;

  /// Whether it does, as [RawDrawAhead.enabled].
  static bool isOn = kIsWeb && !kDebugMode;

  /// Says that there is a page on [backdrop]: its glass is drawn too.
  static void sceneIn(BuildContext context, HyperBackdrop backdrop) =>
      RawDrawAhead.add(
        context,
        HyperFirstUse,
        pieces: [
          for (final piece in _onScene)
            (_) => _Scene(backdrop: backdrop, child: piece),
        ],
        windowPieces: [(_) => _Scene(backdrop: backdrop, child: const _Top())],
      );

  // The dearest first by themselves, so that no frame has more than a few.
  static const List<Widget> _onScene = [
    _Blur(3),
    _Blur(11),
    _Veil(0.5),
    _Veil(1),
    _Glass(_Kind.button, bare: true),
    _Glass(_Kind.button, bare: true, shown: 0.5),
    _Glass(_Kind.button, shown: 0.5),
    _Glass(_Kind.button, lit: true),
    _Glass(_Kind.button, cut: true),
    _Glass(_Kind.card, lit: true),
    _Glass(_Kind.bar, shown: 0.5),
    _Glass(_Kind.bar, cut: true),
    _Glass(_Kind.bar, lit: true),
    _Glass(_Kind.menu, bare: true),
    _Opening(0.12),
    _Opening(0.3),
    _Opening(0.8),
    _Opening(1),
    _Glass(_Kind.menu, lit: true),
    _Glass(_Kind.dialog, shown: 0.5),
    _Glass(_Kind.dialog),
  ];

  static const List<Widget> _plain = [
    _Veil(0.5),
    _Glass(_Kind.button, bare: true),
    _Glass(_Kind.button, shown: 0.5),
    _Glass(_Kind.button, lit: true),
    _Glass(_Kind.button, cut: true),
    _Glass(_Kind.bar, shown: 0.5),
    _Glass(_Kind.bar, cut: true),
    _Glass(_Kind.bar, lit: true),
    _Opening(0.12),
    _Opening(0.3),
    _Opening(0.8),
    _Opening(1),
    _Glass(_Kind.menu),
    _Glass(_Kind.dialog, shown: 0.5),
    _Glass(_Kind.sheet),
    _Words(),
  ];

  // Drawn right on the window: too faint by themselves.
  static const List<Widget> _onWindow = [
    _Top(),
    _Page(0.5),
    _Page(0.03),
    _Page(0.01),
    _Pictures(),
  ];

  @override
  State<HyperFirstUse> createState() => _HyperFirstUseState();
}

class _HyperFirstUseState extends State<HyperFirstUse> {
  // A picture from outside, as an app's own are.
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    if (HyperFirstUse.isOn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  void _load() => ui.decodeImageFromPixels(
    Uint8List.fromList(List.filled(64 * 64 * 4, 1)),
    64,
    64,
    ui.PixelFormat.rgba8888,
    (image) => mounted ? _image = image : image.dispose(),
  );

  @override
  Widget build(BuildContext context) => RawDrawAhead(
    enabled: HyperFirstUse.isOn,
    pieces: [for (final piece in HyperFirstUse._plain) (_) => piece],
    windowPieces: [for (final piece in HyperFirstUse._onWindow) (_) => piece],
    child: widget.child,
  );
}

// The bar of a page that has just begun to scroll, and the one at its foot.
class _Top extends StatelessWidget {
  const _Top();

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const _Veil(1 / 255),
      Center(
        child: Opacity(
          opacity: 1 / 255,
          child: Transform.translate(
            offset: const Offset(0, 0.4),
            child: Text('08', style: HyperTheme.of(context).textTheme.title),
          ),
        ),
      ),
      const _Glass(_Kind.button, shown: 1 / 255),
      const _Glass(_Kind.bar, shown: 1 / 255),
    ],
  );
}

// What stands on a page with a ground of its own.
class _Scene extends StatelessWidget {
  const _Scene({required this.backdrop, required this.child});

  final HyperBackdrop backdrop;
  final Widget child;

  @override
  Widget build(BuildContext context) => HyperTheme(
    data: HyperTheme.of(context).onScene(backdrop.shade),
    child: HyperGrounded(backdrop: backdrop, paints: false, child: child),
  );
}

// What the bar at the top does to a page under it, one blur by itself.
class _Blur extends StatelessWidget {
  const _Blur(this.sigma);

  final double sigma;

  @override
  Widget build(BuildContext context) {
    final by = sigma * hyperFeelOf(context).glass!.blur!;
    if (by <= 0) return const SizedBox.expand();
    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        height: MediaQuery.paddingOf(context).top + 56 + HyperBarVeil.past,
        child: ClipRect(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(
              sigmaX: by,
              sigmaY: by,
              tileMode: TileMode.mirror,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

// The bar of a page that has scrolled.
class _Veil extends StatelessWidget {
  const _Veil(this.shown);

  final double shown;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: SizedBox(
      height: MediaQuery.paddingOf(context).top + 56 + HyperBarVeil.past,
      child: HyperBarVeil(
        part: HyperPart(context, const [], const {}),
        shown: shown,
      ),
    ),
  );
}

enum _Kind { button, card, bar, menu, dialog, sheet }

// One piece, as large and with the corners it has on a page.
class _Glass extends StatelessWidget {
  const _Glass(
    this.kind, {
    this.shown = 1,
    this.lit = false,
    this.bare = false,
    this.cut = false,
  });

  final _Kind kind;
  final double shown;

  // Under a finger; without a shadow and a rim; half outside the window.
  final bool lit, bare, cut;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, const [], const {});
    final c = part.colors;
    final round = part.feel.corners!;
    final face = switch (kind) {
      _Kind.button => HyperFace(
        fill: c.raised,
        material: HyperMaterial.glass,
        radius: 100,
        lift: HyperLift.low,
      ),
      _Kind.card => HyperFace(
        fill: c.card,
        material: HyperMaterial.card,
        radius: 20 * round,
      ),
      _Kind.bar => HyperFace(
        fill: c.bar,
        material: HyperMaterial.glass,
        radius: round == 0 ? 0 : 100,
        lift: HyperLift.low,
      ),
      _Kind.menu => HyperFace(
        fill: c.menu,
        material: HyperMaterial.glass,
        radius: 22 * round,
        smooth: HyperFace.soft,
        lift: HyperLift.high,
      ),
      _Kind.dialog => HyperFace(
        fill: c.float,
        material: HyperMaterial.glass,
        radius: 36 * round,
        smooth: HyperFace.soft,
        lift: HyperLift.modal,
      ),
      _Kind.sheet => HyperFace(
        fill: c.sheet,
        radius: 28 * round,
        lift: HyperLift.modal,
      ),
    };
    final piece = HyperFading(
      opacity: AlwaysStoppedAnimation(shown),
      child: HyperSurface(
        feel: bare
            ? part.feel.merge(const HyperFeel(glass: HyperGlass(rim: 0)))
            : part.feel,
        corners: kind == _Kind.sheet
            ? HyperRoundedCorners.top
            : HyperRoundedCorners.all,
        face: bare ? face.copyWith(lift: HyperLift.none) : face,
        child: SizedBox.fromSize(
          size: switch (kind) {
            _Kind.button => const Size(44, 44),
            _Kind.card => const Size(340, 120),
            _Kind.bar => const Size(280, 64),
            _Kind.menu => const Size(220, 280),
            _ => const Size(340, 240),
          },
        ),
      ),
    );
    // Under a finger it gets a little smaller; on its way it stands between
    // two pixels, or half outside the window.
    final place = Center(
      child: lit
          ? Transform.scale(scale: 0.963, child: piece)
          : cut
          ? Transform.translate(
              offset: Offset(-MediaQuery.sizeOf(context).width / 2, 0.4),
              child: piece,
            )
          : shown < 1
          ? Transform.translate(offset: const Offset(0.4, 0.4), child: piece)
          : piece,
    );
    if (kind == _Kind.dialog || kind == _Kind.sheet) {
      return ColoredBox(color: c.scrim, child: place);
    }
    if (!lit) return place;
    return HyperLightScope(
      child: Builder(
        builder: (context) {
          HyperLightScope.maybeOf(context)!.light
            ..at = MediaQuery.sizeOf(context).center(Offset.zero)
            ..strength = 1;
          return place;
        },
      ),
    );
  }
}

// A menu on its way out of a button, with a word on it.
class _Opening extends StatelessWidget {
  const _Opening(this.way);

  final double way;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: Padding(
      padding: const EdgeInsets.only(left: 40, top: 120),
      child: HyperMenuPanel(
        info: RawPopoverInfo(
          side: RawPopoverSide.below,
          anchorRect: const Rect.fromLTWH(40, 120, 132, 40),
          surfaceRect: const _Fixed(Rect.fromLTWH(40, 120, 204, 240)),
          maxSize: const Size(300, 600),
          animation: AlwaysStoppedAnimation(way),
          close: _nothing,
        ),
        child: SizedBox(
          width: 204,
          height: 240,
          child: Text('A', style: HyperTheme.of(context).textTheme.body),
        ),
      ),
    ),
  );

  static void _nothing() {}
}

class _Fixed extends ValueListenable<Rect?> {
  const _Fixed(this.value);

  @override
  final Rect value;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

// A page on its way in from the side, round at its corners, with a bar.
class _Page extends StatelessWidget {
  const _Page(this.left);

  final double left;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: Transform.translate(
      offset: Offset(MediaQuery.sizeOf(context).width * left + 0.4, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(48 * math.min(left / 0.06, 1)),
        clipBehavior: Clip.antiAliasWithSaveLayer,
        child: const Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: Color(0x01808080)),
            _Glass(_Kind.bar, shown: 1 / 255),
          ],
        ),
      ),
    ),
  );
}

// Pictures as a page shows them: whole, faint, round, with round corners, and
// between two pixels as a page's own picture is on its way to the side.
class _Pictures extends StatelessWidget {
  const _Pictures();

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PicturesPainter(
      context.findAncestorStateOfType<_HyperFirstUseState>()?._image,
      const Color(0x01808080),
      MediaQuery.devicePixelRatioOf(context),
    ),
    size: Size.infinite,
  );
}

class _PicturesPainter extends CustomPainter {
  const _PicturesPainter(this.outside, this.color, this.pixels);

  final ui.Image? outside;
  final Color color;
  final double pixels;

  @override
  void paint(Canvas canvas, Size size) {
    const all = Rect.fromLTWH(0, 0, 96, 96);
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(all, Paint()..color = color);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(96, 96);
    void draw(Rect at, {double shown = 1}) {
      final image = outside;
      if (image == null) return;
      canvas.drawImageRect(
        image,
        const Rect.fromLTWH(0, 0, 64, 64),
        at,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, shown),
      );
    }

    void round(double x, double radius) {
      final at = Rect.fromLTWH(x, 100, 40, 40);
      canvas
        ..save()
        ..clipRRect(RRect.fromRectAndRadius(at, Radius.circular(radius)));
      draw(at);
      canvas.restore();
    }

    round(20, 20);
    round(80, 10);
    draw(const Rect.fromLTWH(140, 100, 40, 40));
    draw(const Rect.fromLTWH(200, 100, 40, 40), shown: 0.5);
    canvas.drawImageRect(
      image,
      all,
      const Offset(-10.4, 160) & (all.size / pixels),
      Paint()..filterQuality = FilterQuality.low,
    );
    // The pill under a place, drawn out sideways under a finger.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(140, 160, 80, 50),
        const Radius.elliptical(28, 25),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = color,
    );
    image.dispose();
    picture.dispose();
  }

  @override
  bool shouldRepaint(_PicturesPainter old) =>
      outside != old.outside || color != old.color || pixels != old.pixels;
}

// Words that get larger with their piece, and a wheel that fades out at both
// ends.
class _Words extends StatelessWidget {
  const _Words();

  @override
  Widget build(BuildContext context) => Center(
    child: Transform.scale(
      scale: 0.87,
      child: Opacity(
        opacity: 0.5,
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (box) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x00000000),
              Color(0x2B000000),
              Color(0x42000000),
              Color(0x42000000),
              Color(0xFF000000),
              Color(0xFF000000),
              Color(0x42000000),
              Color(0x42000000),
              Color(0x2B000000),
              Color(0x00000000),
            ],
            stops: [0, 0.1, 0.2, 0.3, 0.4, 0.6, 0.7, 0.8, 0.9, 1],
          ).createShader(box),
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 1.2, sigmaY: 1.2),
            child: Text('08', style: HyperTheme.of(context).textTheme.headline),
          ),
        ),
      ),
    ),
  );
}
