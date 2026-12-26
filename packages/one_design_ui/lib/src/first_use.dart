import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'face/face.dart';
import 'face/fading.dart';
import 'face/glow.dart';
import 'face/surface.dart';
import 'parts/common.dart';
import 'parts/pickers.dart';
import 'parts/progress.dart';
import 'parts/select.dart';
import 'parts/slider.dart';
import 'theme/theme.dart';

// Not exported.

/// Draws each kind of piece that lets the page through once, too faint to be
/// seen, after the first picture stands: on the web the first swipe doesn't
/// wait for it then.
class OneFirstUse extends StatelessWidget {
  /// Draws them over [child].
  const OneFirstUse({super.key, required this.child});

  /// The app.
  final Widget child;

  /// Whether it does, as [RawDrawAhead.enabled].
  static bool isOn = kIsWeb && !kDebugMode;

  // The dearest first, each by itself, so that no frame has more than a few.
  static const List<Widget> _layered = [
    _Piece(_Kind.button, shown: 0.5),
    _Piece(_Kind.button),
    _Piece(_Kind.button, pressed: true),
    _Piece(_Kind.bar, shown: 0.5),
    _Piece(_Kind.bar, cut: true),
    _Opening(0.12),
    _Opening(0.5),
    _Opening(1),
    _Piece(_Kind.menu),
    _Piece(_Kind.dialog, shown: 0.5),
    _Piece(_Kind.dialog),
    _Piece(_Kind.side),
    _Words(),
    _Values(),
  ];

  // Drawn right on the window: too faint by themselves.
  static const List<Widget> _onWindow = [
    _Fades(),
    _Fades(0.4),
    _Ground(),
    _Piece(_Kind.button, shown: 1 / 255),
    _Piece(_Kind.bar, shown: 1 / 255),
    _Page(0.5),
    _Page(0.02),
  ];

  static List<WidgetBuilder> _built(List<Widget> pieces) => [
    for (final piece in pieces) (_) => piece,
  ];

  @override
  Widget build(BuildContext context) => RawDrawAhead(
    enabled: isOn,
    pieces: _built(_layered),
    windowPieces: _built(_onWindow),
    child: child,
  );
}

enum _Kind { button, bar, menu, dialog, side }

// One piece, as large and with the corners it has on a page.
class _Piece extends StatelessWidget {
  const _Piece(
    this.kind, {
    this.shown = 1,
    this.pressed = false,
    this.cut = false,
  });

  final _Kind kind;
  final double shown;

  // Under a finger; half outside the window.
  final bool pressed, cut;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, const [], const {});
    final c = part.colors;
    final round = part.feel.corners!;
    final (face, size) = switch (kind) {
      _Kind.button => (
        OneFace(
          fill: c.bar,
          radius: 100,
          through: OneFace.buttonThrough,
          lift: OneLift.low,
        ),
        const Size(48, 48),
      ),
      _Kind.bar => (
        OneFace(
          fill: c.bar,
          radius: round == 0 ? 0 : 100,
          through: OneFace.barThrough,
          lift: OneLift.low,
        ),
        const Size(320, 56),
      ),
      _Kind.menu => (
        OneFace(
          fill: c.menu,
          radius: 24 * round,
          smooth: OneFace.running,
          through: OneFace.barThrough,
          lift: OneLift.high,
        ),
        const Size(220, 280),
      ),
      _Kind.dialog => (
        OneFace(
          fill: c.float,
          radius: 26 * round,
          through: OneFace.dialogThrough,
        ),
        const Size(360, 240),
      ),
      _Kind.side => (
        OneFace(fill: c.side, radius: 26 * round, lift: OneLift.high),
        const Size(311, 600),
      ),
    };
    final piece = OneFading(
      opacity: AlwaysStoppedAnimation(shown),
      child: OneSurface(
        feel: part.feel,
        face: face,
        child: SizedBox.fromSize(size: size),
      ),
    );
    // Under a finger it gets a little smaller; on its way it stands between
    // two pixels, or half outside the window.
    final place = Center(
      child: pressed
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
    return kind == _Kind.dialog
        ? ColoredBox(color: c.scrim, child: place)
        : place;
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
      child: OneMenuPanel(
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
          child: Text('A', style: OneTheme.of(context).textTheme.body),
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

// How a page goes out at its top and its foot, and a name half gone; while the
// page comes in they stand [between] two pixels.
class _Fades extends StatelessWidget {
  const _Fades([this.between = 0]);

  final double between;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final page = theme.colors.page.withValues(alpha: 1 / 255);
    return Transform.translate(
      offset: Offset(between, 0),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: 90,
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [page, page.withValues(alpha: 0)],
                    stops: const [0.34, 1],
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              height: 150,
              width: double.infinity,
              child: DecoratedBox(
                decoration: oneFootFade(OneGroundLook.plain(page)),
              ),
            ),
          ),
          Center(
            child: Opacity(
              opacity: 1 / 255,
              child: Transform.translate(
                offset: const Offset(0, 0.4),
                child: Text('08', style: theme.textTheme.largeTitle),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// A soft colour behind a page, with a card and a field on it.
class _Ground extends StatelessWidget {
  const _Ground();

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: 1 / 255,
    child: OneGlowGround(
      glow: const OneGlow(),
      child: Center(
        child: Builder(
          builder: (context) {
            final part = OnePart(context, const [], const {});
            return Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 20,
              children: [
                part.surface(
                  oneCardFace(part),
                  child: const SizedBox(width: 300, height: 120),
                ),
                part.surface(
                  OneFace(
                    fill: part.colors.field,
                    edge: part.colors.rule,
                    edgeWidth: 0.7,
                    lift: OneLift.low,
                  ),
                  child: const SizedBox(width: 300, height: 50),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

// A page on its way in from the side, half clear and between two pixels.
class _Page extends StatelessWidget {
  const _Page(this.left);

  final double left;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: Transform.translate(
      offset: Offset(MediaQuery.sizeOf(context).width * left + 0.4, 0),
      child: Opacity(
        opacity: 1 / 255,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: OneTheme.of(context).colors.page),
            Center(
              child: Text('08', style: OneTheme.of(context).textTheme.body),
            ),
          ],
        ),
      ),
    ),
  );
}

// A wheel that goes out at both ends.
class _Words extends StatelessWidget {
  const _Words();

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: 200,
      child: OneWheelPicker(
        columns: [
          OneWheelColumn(
            semanticLabel: '',
            itemCount: 5,
            itemLabel: (i) => '$i',
          ),
        ],
        selection: const [2],
        onChanged: _nothing,
      ),
    ),
  );

  static void _nothing(List<int> _) {}
}

// A slider and a bar, whose values are cut round.
class _Values extends StatelessWidget {
  const _Values();

  @override
  Widget build(BuildContext context) => const Center(
    child: SizedBox(
      width: 240,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OneSlider(value: 0.4, onChanged: _nothing),
          OneProgressBar(value: 0.4),
        ],
      ),
    ),
  );

  static void _nothing(double _) {}
}
