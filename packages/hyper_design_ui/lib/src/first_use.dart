import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'face/bend.dart';
import 'face/face.dart';
import 'face/fading.dart';
import 'face/light.dart';
import 'face/scene.dart';
import 'face/surface.dart';
import 'icons/icons.dart';
import 'parts/app_bar.dart';
import 'parts/button.dart';
import 'parts/card.dart';
import 'parts/choices.dart';
import 'parts/common.dart';
import 'parts/foot_veil.dart';
import 'parts/select.dart';
import 'theme/style.dart';
import 'theme/theme.dart';

// Not exported.

/// Draws what an app's first page and the first press on it bring, too faint to
/// be seen, once that page stands: on the web the first scroll doesn't wait for
/// it then.
class HyperFirstUse extends StatelessWidget {
  /// Draws them over [child].
  const HyperFirstUse({super.key, required this.child});

  /// The app.
  final Widget child;

  /// Whether it does, as [RawDrawAhead.enabled].
  static bool isOn = kIsWeb && !kDebugMode;

  /// Says that there is a page on [backdrop], kept in [picture]: its glass is
  /// drawn too.
  static void sceneIn(
    BuildContext context,
    HyperBackdrop backdrop,
    HyperPicture picture,
  ) => RawDrawAhead.add(
    context,
    HyperFirstUse,
    pieces: [
      for (final piece in _pieces)
        (_) => _Scene(backdrop: backdrop, picture: picture, child: piece),
    ],
  );

  // What a scroll needs comes first, then a press, a menu, a dialog. One new
  // kind in each: a finger that comes down in between waits for the frame it is
  // in.
  static const List<Widget> _pieces = [
    _Page(),
    _Page(foot: true),
    _Page(head: 0.5),
    _Page(head: 1),
    _Page(foot: true, lit: true),
    _Page(over: _Opening(0.3)),
    _Page(over: _Opening(1)),
    _Page(over: _Dialog()),
  ];

  @override
  Widget build(BuildContext context) => RawDrawAhead(
    enabled: isOn,
    pieces: [for (final piece in _pieces) (_) => piece],
    child: child,
  );
}

// The look of a page on a picture, and that picture.
class _Scene extends StatelessWidget {
  const _Scene({
    required this.backdrop,
    required this.picture,
    required this.child,
  });

  final HyperBackdrop backdrop;
  final HyperPicture picture;
  final Widget child;

  @override
  Widget build(BuildContext context) => HyperTheme(
    data: HyperTheme.of(context).onScene(backdrop.shade),
    child: HyperGrounded(
      backdrop: backdrop,
      paints: false,
      picture: picture,
      child: child,
    ),
  );
}

// A page of its own, with cards that a scroll has left between two pixels, and on
// it the bar at its [head], so far there, or the one at its [foot].
class _Page extends StatelessWidget {
  const _Page({this.head = 0, this.foot = false, this.lit = false, this.over});

  final double head;

  // Whether it has a bar at its foot, and a finger is on that.
  final bool foot, lit;

  // What has opened over it.
  final Widget? over;

  @override
  Widget build(BuildContext context) {
    final page = HyperTheme.of(context).colors.page;
    Widget cards = const Padding(
      padding: EdgeInsets.fromLTRB(12, 24.4, 12, 50),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [_Card(), _Card()],
      ),
    );
    if (foot) {
      cards = MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(padding: const EdgeInsets.only(bottom: 110)),
        child: HyperFootScope(
          floats: true,
          hides: false,
          safe: 0,
          layers: const <HyperStyle?>[],
          child: HyperFootVeil(child: cards),
        ),
      );
    }
    final bar = Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 26),
        child: BackdropGroup(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              _Glass(isBar: true, isDown: lit),
              const _Glass(),
            ],
          ),
        ),
      ),
    );
    return RawBackdropScope(
      color: page,
      child: Stack(
        fit: StackFit.expand,
        children: [
          cards,
          if (head > 0)
            Align(
              alignment: Alignment.topCenter,
              child: BackdropGroup(
                child: SizedBox(
                  height:
                      MediaQuery.paddingOf(context).top +
                      56 +
                      HyperBarVeil.past,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      HyperBarVeil(
                        part: HyperPart(context, const [], const {}),
                        shown: head,
                      ),
                      // As far there as the veil is.
                      Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: HyperFading(
                            opacity: AlwaysStoppedAnimation(head),
                            child: const _Glass(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (foot)
            if (lit)
              HyperLightScope(
                child: Builder(
                  builder: (context) {
                    final size = MediaQuery.sizeOf(context);
                    HyperLightScope.maybeOf(context)!.light
                      ..at = Offset(size.width / 2, size.height - 58)
                      ..strength = 1;
                    return bar;
                  },
                ),
              )
            else
              bar,
          ?over,
        ],
      ),
    );
  }
}

// A card with words, an icon, a box to tick and two buttons.
class _Card extends StatelessWidget {
  const _Card();

  @override
  Widget build(BuildContext context) => const HyperCard(
    child: Row(
      spacing: 8,
      children: [
        _icon,
        HyperCheckbox(value: false, onChanged: _choose),
        Expanded(child: Text('08')),
        HyperButton.primary(onPressed: _nothing, child: Text('08')),
        HyperButton(onPressed: _nothing, child: Text('08')),
      ],
    ),
  );
}

void _nothing() {}

void _choose(bool? _) {}

const _icon = HyperIcon(HyperIcons.back, weight: 2);

// A bar or a button that floats, with an icon.
class _Glass extends StatelessWidget {
  const _Glass({this.isBar = false, this.isDown = false});

  // Whether it is a bar; whether a finger is on it.
  final bool isBar, isDown;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, const [], const {});
    final c = part.colors;
    final piece = HyperSurface(
      feel: part.feel,
      face: HyperFace(
        fill: isBar ? c.bar : c.raised,
        material: HyperMaterial.glass,
        radius: part.feel.corners! == 0 ? 0 : 100,
        lift: HyperLift.low,
      ),
      child: SizedBox(
        width: isBar ? 280 : 44,
        height: isBar ? 64 : 44,
        child: const Center(child: _icon),
      ),
    );
    return isDown ? Transform.scale(scale: 0.963, child: piece) : piece;
  }
}

// A dialog half there over a dimmed page.
class _Dialog extends StatelessWidget {
  const _Dialog();

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, const [], const {});
    return ColoredBox(
      color: part.colors.scrim,
      child: Center(
        child: HyperFading(
          opacity: const AlwaysStoppedAnimation(0.5),
          child: HyperSurface(
            feel: part.feel,
            face: HyperFace(
              fill: part.colors.float,
              material: HyperMaterial.glass,
              radius: 36 * part.feel.corners!,
              smooth: HyperFace.soft,
              lift: HyperLift.modal,
            ),
            child: const SizedBox(
              width: 340,
              height: 240,
              child: Center(child: Text('08')),
            ),
          ),
        ),
      ),
    );
  }
}

// A menu on its way out of a button, with two rows, one under a finger.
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
        child: const SizedBox(
          width: 204,
          height: 240,
          child: Column(
            children: [
              HyperMenuRow(leading: _icon, label: Text('08')),
              HyperMenuRow(
                leading: _icon,
                label: Text('08'),
                states: {WidgetState.pressed},
              ),
            ],
          ),
        ),
      ),
    ),
  );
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
