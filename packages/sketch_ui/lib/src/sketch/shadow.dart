/// Sketch's shadow: a second outline behind a surface.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'hatch.dart';

/// The shadow of cards, dialogs, sheets, menus and toasts: their outline again, moved by [offset] and filled with
/// [color] or with the lines of [hatch]. Set it in [SketchThemeData.shadow]; by default there is none.
///
/// ```dart
/// SketchThemeData.light().copyWith(shadow: const SketchShadow(offset: Offset(5, 5), hatch: SketchHatch.dense))
/// ```
///
/// {@category Theme}
@immutable
class SketchShadow with Diagnosticable {
  /// A shadow with the given values.
  const SketchShadow({
    this.offset = const Offset(4, 4),
    this.hatch,
    this.color,
  });

  /// How far the shadow is moved: [Offset.dx] towards the end, and [Offset.dy] down.
  final Offset offset;

  /// The lines that fill it; null fills it with a plain colour.
  final SketchHatch? hatch;

  /// The colour; null uses that of the outline.
  final Color? color;

  /// A copy with the given values replaced.
  SketchShadow copyWith({Offset? offset, SketchHatch? hatch, Color? color}) =>
      SketchShadow(
        offset: offset ?? this.offset,
        hatch: hatch ?? this.hatch,
        color: color ?? this.color,
      );

  /// The shadow at [t] between [a] and [b]. Null counts as a shadow that isn't moved.
  static SketchShadow? lerp(SketchShadow? a, SketchShadow? b, double t) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    if (a == null && b == null) return null;
    final from = a ?? b!.copyWith(offset: Offset.zero);
    final to = b ?? a!.copyWith(offset: Offset.zero);
    final h = from.hatch == null || to.hatch == null
        ? (t < 0.5 ? from.hatch : to.hatch)
        : SketchHatch.lerp(from.hatch!, to.hatch!, t);
    return SketchShadow(
      offset: Offset.lerp(from.offset, to.offset, t)!,
      hatch: h,
      color: from.color == null || to.color == null
          ? (t < 0.5 ? from.color : to.color)
          : Color.lerp(from.color, to.color, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SketchShadow &&
      other.offset == offset &&
      other.hatch == hatch &&
      other.color == color;

  @override
  int get hashCode => Object.hash(offset, hatch, color);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Offset>('offset', offset))
      ..add(
        DiagnosticsProperty<SketchHatch>('hatch', hatch, defaultValue: null),
      )
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
