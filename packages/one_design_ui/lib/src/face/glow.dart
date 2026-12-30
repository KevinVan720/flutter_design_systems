import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawGradient;

import '../theme/colors.dart';
import '../theme/feel.dart';
import '../theme/theme.dart';
import 'fading.dart';
import 'ground.dart';
import 'soft.dart';

/// A soft colour behind a page that is about a person, such as their day or
/// their health. Settings and long lists look better without one. The cards on
/// such a page let some of it through.
///
/// [OneFeel.glow] makes it weaker or stronger in the whole app; with 0 there is
/// none, and with the system setting for more contrast neither.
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
/// {@category Surfaces}
@immutable
class OneGlow with Diagnosticable {
  /// A soft colour made from the accent colour, or [color].
  const OneGlow({this.color, this.page, this.place = const Alignment(0, 0.54)});

  /// The colour where it is strongest; null makes it from the accent colour.
  final Color? color;

  /// The colour of the page behind it; null takes the theme's.
  final Color? page;

  /// Where on the page it is strongest.
  final Alignment place;

  /// The colour that goes with [accent]: very pale in light mode, and very deep
  /// in dark mode.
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

/// The colours of a page from its top to its bottom.
@immutable
class OneGroundLook {
  /// The one colour [page].
  const OneGroundLook.plain(this.page)
    : color = page,
      place = Alignment.center,
      strength = 0;

  const OneGroundLook._(this.page, this.color, this.place, this.strength);

  /// [glow] with the theme at [context]; null for a page without one.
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

  /// The colour of the page, or of the glow on it.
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

  /// Draws it in [box], with a gradient if [fine].
  void paint(Canvas canvas, Rect box, {bool fine = true}) {
    if (strength == 0) {
      canvas.drawRect(box, Paint()..color = page);
      return;
    }
    final middle = place.withinRect(box);
    if (fine) {
      const steps = 11;
      canvas.drawRect(
        box,
        Paint()
          ..shader = RawGradient.radial(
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

/// A [OneGlow] behind [child], for a page of your own; [OneScreen] has one
/// already. It draws nothing where the same glow is behind the whole window
/// (`OneScaffold.glow`).
///
/// {@category Surfaces}
class OneGlowGround extends StatelessWidget {
  /// [glow] behind [child]; null for none.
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

/// Tells what fades into a page which colours the page has.
class OneGroundScope extends InheritedWidget {
  /// [look] for [child].
  const OneGroundScope({super.key, required this.look, required super.child});

  /// The colours of the page; null for a plain one.
  final OneGroundLook? look;

  /// The colours of the page at [context].
  static OneGroundLook of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneGroundScope>()?.look ??
      OneGroundLook.plain(OneTheme.of(context).colors.page);

  @override
  bool updateShouldNotify(OneGroundScope old) => look != old.look;
}
