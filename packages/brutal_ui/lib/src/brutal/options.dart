/// The options of Brutalism: the shadow, the border, the press, capitals and
/// the keyboard focus. Each is a value of the [BrutalThemeData].
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart' show BrutalMetrics;

/// The thickness of the bar for the keyboard focus by default
/// ([BrutalFocusStyle.width]): as high as the shadow below a surface.
const double brutalFocusBar = 2 * BrutalMetrics.focusWidth;

/// How the hard shadow is filled.
enum BrutalShadowFill {
  /// In one colour, as by default.
  solid,

  /// With thin lines at [BrutalShadow.angle], [BrutalShadow.spacing] apart.
  hatched,

  /// With stripes at [BrutalShadow.angle], as wide as the gaps between them.
  striped,

  /// With round dots, [BrutalShadow.spacing] apart.
  dotted,

  /// Not at all: only its outline is drawn.
  outline,
}

/// The hard shadow of what can be pressed: its place, colour and pattern.
///
/// [offset] is how far it is from its surface, towards the end and down, which
/// is also how far a press moves the surface. `Offset.zero` has no shadow, and
/// a negative one goes up or towards the start.
///
/// ```dart
/// const BrutalShadow(offset: Offset(6, 6), fill: BrutalShadowFill.hatched)
/// ```
@immutable
class BrutalShadow with Diagnosticable {
  /// A shadow at this [offset] from its surface.
  const BrutalShadow({
    this.offset = const Offset(4, 4),
    this.color,
    this.fill = BrutalShadowFill.solid,
    this.weight,
    this.spacing,
    this.angle = 0.7853981633974483,
  });

  /// No shadow. A press then doesn't move the surface.
  static const BrutalShadow none = BrutalShadow(offset: Offset.zero);

  /// The distance from the surface, towards the end and down.
  final Offset offset;

  /// The colour; null uses that of the text.
  final Color? color;

  /// How it is filled.
  final BrutalShadowFill fill;

  /// The width of the lines or the radius of the dots; null uses the width of
  /// the border.
  final double? weight;

  /// The distance from one line or dot to the next; null uses 3 times the
  /// [weight] for lines, 4 for stripes and 3.5 for dots.
  final double? spacing;

  /// The angle of the lines or stripes in radians: 45 degrees by default.
  final double angle;

  /// Whether there is a shadow.
  bool get casts => offset != Offset.zero;

  /// The [offset] in a text of this [direction].
  Offset shiftIn(TextDirection direction) =>
      direction == TextDirection.rtl ? Offset(-offset.dx, offset.dy) : offset;

  /// A copy with the given values replaced.
  BrutalShadow copyWith({
    Offset? offset,
    Color? color,
    BrutalShadowFill? fill,
    double? weight,
    double? spacing,
    double? angle,
  }) => BrutalShadow(
    offset: offset ?? this.offset,
    color: color ?? this.color,
    fill: fill ?? this.fill,
    weight: weight ?? this.weight,
    spacing: spacing ?? this.spacing,
    angle: angle ?? this.angle,
  );

  /// A shadow between [a] and [b]. The way it is filled changes in the middle.
  static BrutalShadow lerp(BrutalShadow a, BrutalShadow b, double t) {
    if (identical(a, b)) return a;
    return BrutalShadow(
      offset: Offset.lerp(a.offset, b.offset, t)!,
      color: Color.lerp(a.color, b.color, t),
      fill: t < 0.5 ? a.fill : b.fill,
      weight: lerpDouble(a.weight, b.weight, t),
      spacing: lerpDouble(a.spacing, b.spacing, t),
      angle: lerpDouble(a.angle, b.angle, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BrutalShadow &&
      other.offset == offset &&
      other.color == color &&
      other.fill == fill &&
      other.weight == weight &&
      other.spacing == spacing &&
      other.angle == angle;

  @override
  int get hashCode => Object.hash(offset, color, fill, weight, spacing, angle);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Offset>('offset', offset))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(EnumProperty<BrutalShadowFill>('fill', fill))
      ..add(DoubleProperty('weight', weight, defaultValue: null))
      ..add(DoubleProperty('spacing', spacing, defaultValue: null))
      ..add(DoubleProperty('angle', angle));
  }
}

/// How borders are drawn.
enum BrutalBorderLine {
  /// As one line, as by default.
  single,

  /// As two lines, as in a newspaper, together as wide as one.
  double,
}

/// What a press does to a surface with a shadow.
enum BrutalPress {
  /// It moves into the shadow until that is covered, as by default.
  sink,

  /// It moves away from the shadow by half the distance.
  lift,

  /// Nothing.
  none,
}

/// How small headings, tags and the names in a bar are written.
enum BrutalLettering {
  /// In capitals, as by default.
  upper,

  /// As the app wrote them.
  asWritten,
}

/// The form of the keyboard focus.
enum BrutalFocusForm {
  /// A bar along the lower edge, as by default: on the shadow below a raised
  /// surface, and inside a flat one.
  bar,

  /// An outline around the surface, [BrutalFocusStyle.gap] away from it.
  outline,

  /// Nothing, for an app that shows the focus in its own way.
  none,
}

/// How the keyboard focus looks: its form, colour, width and distance. It is
/// shown only while the user uses the keyboard.
///
/// ```dart
/// const BrutalFocusStyle(form: BrutalFocusForm.outline, color: Color(0xFF2B50FF), width: 3)
/// ```
@immutable
class BrutalFocusStyle with Diagnosticable {
  /// A focus of this [form]. Without a [width], an outline is
  /// [BrutalMetrics.focusWidth] wide and a bar twice that.
  const BrutalFocusStyle({
    this.form = BrutalFocusForm.bar,
    this.color,
    double? width,
    this.gap = BrutalMetrics.focusGap,
  }) : width =
           width ??
           (identical(form, BrutalFocusForm.bar)
               ? brutalFocusBar
               : BrutalMetrics.focusWidth);

  /// The form.
  final BrutalFocusForm form;

  /// The colour; null uses the accent colour.
  final Color? color;

  /// The thickness of the bar or the width of the outline.
  final double width;

  /// How far an outline is from the surface, or a bar from the edge of its
  /// cell.
  final double gap;

  /// A copy with the given values replaced. A new [form] has its own default
  /// width, unless a width was set.
  BrutalFocusStyle copyWith({
    BrutalFocusForm? form,
    Color? color,
    double? width,
    double? gap,
  }) => BrutalFocusStyle(
    form: form ?? this.form,
    color: color ?? this.color,
    width:
        width ??
        (this.width == BrutalFocusStyle(form: this.form).width
            ? null
            : this.width),
    gap: gap ?? this.gap,
  );

  /// A focus between [a] and [b]. The form changes in the middle.
  static BrutalFocusStyle lerp(
    BrutalFocusStyle a,
    BrutalFocusStyle b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return BrutalFocusStyle(
      form: t < 0.5 ? a.form : b.form,
      color: Color.lerp(a.color, b.color, t),
      width: lerpDouble(a.width, b.width, t)!,
      gap: lerpDouble(a.gap, b.gap, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BrutalFocusStyle &&
      other.form == form &&
      other.color == color &&
      other.width == width &&
      other.gap == gap;

  @override
  int get hashCode => Object.hash(form, color, width, gap);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<BrutalFocusForm>('form', form))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('width', width))
      ..add(DoubleProperty('gap', gap));
  }
}
