import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/colors.dart';
import '../theme/feel.dart';
import '../theme/theme.dart';
import 'fading.dart';
import 'ground.dart';
import 'soft.dart';

/// The soft colour behind a page that is about the one who holds it: their day,
/// their health, a talk. Pages of settings and long lists stay plain.
///
/// It is strongest at one [place], in the lower part of the page when nothing is
/// said, and gone towards the top. Cards on such a page let some of it through
/// and have a slight shadow.
///
/// ```dart
/// OneScreen(
///   glow: const OneGlow(),
///   appBar: const OneSliverAppBar(title: Text('Today'), isLarge: false),
///   slivers: [
///     SliverList.list(children: cards),
///   ],
/// )
/// ```
///
/// [OneFeel.glow] makes it weaker or stronger in a whole app, and at 0 every page
/// is plain. Someone who asks their system for more contrast gets plain pages.
///
/// {@category Surfaces}
@immutable
class OneGlow with Diagnosticable {
  /// A soft colour made from the accent, or [color].
  const OneGlow({this.color, this.page, this.place = const Alignment(0, 0.54)});

  /// The colour where it is strongest; made from the accent when null.
  final Color? color;

  /// The colour of the page it lies on; the theme's when null.
  final Color? page;

  /// Where on the page it is strongest.
  final Alignment place;

  /// The colour that goes with [accent]: a neighbour of it, very pale in the
  /// light look and very deep in the dark one.
  static Color colorFor(
    Color accent, {
    Brightness brightness = Brightness.light,
  }) {
    final own = HSLColor.fromColor(accent);
    final dark = brightness == Brightness.dark;
    return HSLColor.fromAHSL(
      1,
      (own.hue + 30) % 360,
      own.saturation * (dark ? 0.45 : 0.74),
      dark ? 0.115 : 0.94,
    ).toColor();
  }

  @override
  bool operator ==(Object other) =>
      other is OneGlow &&
      other.color == color &&
      other.page == page &&
      other.place == place;

  @override
  int get hashCode => Object.hash(color, page, place);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('page', page, defaultValue: null))
      ..add(DiagnosticsProperty<Alignment>('place', place));
  }
}

/// A page's colours from its top to its foot. Not exported.
@immutable
class OneGroundLook {
  /// Plain [page].
  const OneGroundLook.plain(this.page)
    : color = page,
      place = Alignment.center,
      strength = 0;

  const OneGroundLook._(this.page, this.color, this.place, this.strength);

  /// [glow] as the theme at [context] shows it; null where a page is plain.
  static OneGroundLook? of(BuildContext context, OneGlow? glow) {
    if (glow == null) return null;
    final strength = oneFeelOf(context).glow!;
    if (strength == 0 || (MediaQuery.maybeHighContrastOf(context) ?? false)) {
      return null;
    }
    final theme = OneTheme.of(context);
    final OneColors colors = theme.colors;
    return OneGroundLook._(
      glow.page ?? colors.page,
      glow.color ??
          OneGlow.colorFor(
            theme.feel.accent ?? colors.accent,
            brightness: colors.brightness,
          ),
      glow.place,
      strength,
    );
  }

  /// The colour the other one lies on, and that one.
  final Color page, color;

  /// Where it is strongest.
  final Alignment place;

  /// How strong it is there.
  final double strength;

  // How far it reaches, as shares of the page's sides, and how many times as far
  // until nothing is left of it.
  static const double _across = 0.75, _down = 0.3, _end = 2.4;

  static double _share(double far) => math.exp(-far * far);

  /// The colour at [share] of the page's height, from its top.
  Color at(double share) {
    if (strength == 0) return page;
    final far = (share - (place.y + 1) / 2) / _down;
    // Between the middle and the sides.
    return _mix(0.88 * _share(far));
  }

  Color _mix(double share) =>
      Color.lerp(page, color, (strength * share).clamp(0.0, 1.0))!;

  /// Paints it in [box]; [fine] with a gradient, whose steps can't be seen but
  /// which a first picture would have to wait for.
  void paint(Canvas canvas, Rect box, {bool fine = true}) {
    if (strength == 0) {
      canvas.drawRect(box, Paint()..color = page);
      return;
    }
    final middle = place.withinRect(box);
    if (fine) {
      const steps = 14;
      canvas.drawRect(
        box,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset.zero,
            _end,
            [
              for (var i = 0; i <= steps; i++)
                i == steps ? page : _mix(_share(_end * i / steps)),
            ],
            [for (var i = 0; i <= steps; i++) i / steps],
            TileMode.clamp,
            (Matrix4.translationValues(
                  middle.dx,
                  middle.dy,
                  0,
                )..scaleByDouble(box.width * _across, box.height * _down, 1, 1))
                .storage,
          ),
      );
      return;
    }
    onePaintNet(
      canvas,
      box,
      columns: 13,
      rows: 33,
      colorAt: (at) {
        final x = (at.dx - middle.dx) / (box.width * _across);
        final y = (at.dy - middle.dy) / (box.height * _down);
        return _mix(math.exp(-x * x - y * y));
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is OneGroundLook &&
      other.page == page &&
      other.color == color &&
      other.place == place &&
      other.strength == strength;

  @override
  int get hashCode => Object.hash(page, color, place, strength);
}

/// The soft colour of a page behind [child], for a page an app lays out by
/// itself; [OneScreen] has one of its own.
///
/// The parts on it are told what they stand on. Where the same colour lies
/// behind the whole window already (`OneScaffold.glow`) it paints nothing.
///
/// {@category Surfaces}
class OneGlowGround extends StatelessWidget {
  /// [glow] behind [child]; a plain page when null.
  const OneGlowGround({super.key, required this.glow, required this.child});

  /// The soft colour.
  final OneGlow? glow;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = OneGroundLook.of(context, glow);
    final under = context
        .dependOnInheritedWidgetOfExactType<OneGroundScope>()
        ?.look;
    return CustomPaint(
      painter: look == null || look == under
          ? null
          : _GroundPainter(look, OneThrough.of(context)),
      child: OneGroundScope(
        look: look,
        child: OneGround(
          kind: look == null ? OneGroundKind.page : OneGroundKind.glow,
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<OneGlow>('glow', glow, defaultValue: null),
    );
  }
}

class _GroundPainter extends CustomPainter {
  _GroundPainter(this.look, this.ready) : super(repaint: ready);

  final OneGroundLook look;

  // Whether the graphics card knows the gradient.
  final Animation<double> ready;

  @override
  void paint(Canvas canvas, Size size) =>
      look.paint(canvas, Offset.zero & size, fine: !ready.isDismissed);

  @override
  bool shouldRepaint(_GroundPainter old) =>
      look != old.look || ready != old.ready;
}

/// Tells what fades into a page which colours the page has. Not exported.
class OneGroundScope extends InheritedWidget {
  /// [look] for the parts in [child].
  const OneGroundScope({super.key, required this.look, required super.child});

  /// The page's colours; null where it is plain.
  final OneGroundLook? look;

  /// The colours of the page at [context].
  static OneGroundLook of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneGroundScope>()?.look ??
      OneGroundLook.plain(OneTheme.of(context).colors.page);

  @override
  bool updateShouldNotify(OneGroundScope old) => look != old.look;
}
