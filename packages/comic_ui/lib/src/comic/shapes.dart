/// The shapes of Comic's components.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:ui_core/ui_core.dart'
    show RawCorner, RawCornerStyle, RawShapeScheme;

/// The shape of each kind of component. [ComicThemeData.shapes] has those of
/// the theme's `shapeScheme`.
///
/// Comic's own are square.
///
/// ```dart
/// ComicTheme.of(context).shapes.medium
/// ```
@immutable
class ComicShapes with Diagnosticable {
  /// Creates the shapes, square unless you give others.
  const ComicShapes({
    this.small = const RoundedRectangleBorder(),
    this.medium = const RoundedRectangleBorder(),
    this.large = const RoundedRectangleBorder(),
    this.capsule = const RoundedRectangleBorder(),
    this.full = const StadiumBorder(),
  });

  /// The shapes with the corners of [scheme].
  factory ComicShapes.of(RawShapeScheme scheme) {
    final c = scheme.corners;
    if (c.style != RawCornerStyle.round) {
      return ComicShapes(
        small: c.border(RawCorner.small),
        medium: c.border(RawCorner.medium),
        large: c.border(RawCorner.large),
        capsule: c.border(RawCorner.extraSmall),
      );
    }
    OutlinedBorder at(double r) => r <= 0
        ? const RoundedRectangleBorder()
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(r)),
          );
    return ComicShapes(
      small: at(c.small),
      medium: at(c.medium),
      large: at(c.large),
      capsule: at(c.extraSmall),
    );
  }

  /// Buttons, fields and other small controls.
  final OutlinedBorder small;

  /// Cards, menus, snack bars and tooltips.
  final OutlinedBorder medium;

  /// Dialogs and sheets.
  final OutlinedBorder large;

  /// Chips, badges, switches, segmented buttons and progress bars.
  final OutlinedBorder capsule;

  /// Round things, such as avatars.
  final OutlinedBorder full;

  /// A copy with the given shapes replaced.
  ComicShapes copyWith({
    OutlinedBorder? small,
    OutlinedBorder? medium,
    OutlinedBorder? large,
    OutlinedBorder? capsule,
    OutlinedBorder? full,
  }) => ComicShapes(
    small: small ?? this.small,
    medium: medium ?? this.medium,
    large: large ?? this.large,
    capsule: capsule ?? this.capsule,
    full: full ?? this.full,
  );

  /// Between [a] and [b] at [t].
  static ComicShapes lerp(ComicShapes a, ComicShapes b, double t) {
    if (t == 0) return a;
    if (t == 1) return b;
    return ComicShapes(
      small: OutlinedBorder.lerp(a.small, b.small, t)!,
      medium: OutlinedBorder.lerp(a.medium, b.medium, t)!,
      large: OutlinedBorder.lerp(a.large, b.large, t)!,
      capsule: OutlinedBorder.lerp(a.capsule, b.capsule, t)!,
      full: OutlinedBorder.lerp(a.full, b.full, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ComicShapes &&
      other.small == small &&
      other.medium == medium &&
      other.large == large &&
      other.capsule == capsule &&
      other.full == full;

  @override
  int get hashCode => Object.hash(small, medium, large, capsule, full);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<OutlinedBorder>('small', small))
      ..add(DiagnosticsProperty<OutlinedBorder>('medium', medium))
      ..add(DiagnosticsProperty<OutlinedBorder>('large', large))
      ..add(DiagnosticsProperty<OutlinedBorder>('capsule', capsule))
      ..add(DiagnosticsProperty<OutlinedBorder>('full', full));
  }
}
