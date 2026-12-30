/// The effects of an old screen.
library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The effects of an old screen over the whole app, such as a glow and dark lines; it is [TermThemeData.crt].
///
/// They are off by default: the glow costs time on every frame. A light theme has no glow and lighter lines. For one
/// widget, use a `TermCrtScreen`.
///
/// ```dart
/// final theme = TermThemeData.dark().copyWith(crt: TermCrt.phosphor);
/// const faint = TermCrt(glow: 0.15, scanlines: 0.06);
/// ```
@immutable
class TermCrt with Diagnosticable {
  /// Effects of your own; 0 turns one off.
  const TermCrt({
    this.glow = 0,
    this.glowRadius = 3,
    this.scanlines = 0,
    this.scanlinePitch = 3,
    this.tint,
    this.vignette = 0,
  });

  /// No effects.
  static const off = TermCrt();

  /// A weak glow and light lines, in the app's own colours.
  static const subtle = TermCrt(glow: 0.25, scanlines: 0.1, vignette: 0.12);

  /// A green screen.
  static const phosphor = TermCrt(
    glow: 0.3,
    scanlines: 0.15,
    tint: Color(0xFF8CFFA8),
    vignette: 0.3,
  );

  /// An amber screen.
  static const amber = TermCrt(
    glow: 0.3,
    scanlines: 0.15,
    tint: Color(0xFFFFC870),
    vignette: 0.3,
  );

  /// How strong the glow of light text and backgrounds is, from 0 to 1. Above 0.3 the label of a filled button gets
  /// hard to read.
  final double glow;

  /// How far the glow reaches.
  final double glowRadius;

  /// How dark the lines across the screen are, from 0 to 1.
  final double scanlines;

  /// The distance from one line to the next.
  final double scanlinePitch;

  /// The one colour of the screen, in shades; null keeps the app's colours.
  final Color? tint;

  /// How dark the corners of the screen are, from 0 to 1.
  final double vignette;

  /// Whether there are no effects.
  bool get isOff =>
      glow <= 0 && scanlines <= 0 && tint == null && vignette <= 0;

  /// A copy with the given values replaced.
  TermCrt copyWith({
    double? glow,
    double? glowRadius,
    double? scanlines,
    double? scanlinePitch,
    Color? tint,
    double? vignette,
  }) => TermCrt(
    glow: glow ?? this.glow,
    glowRadius: glowRadius ?? this.glowRadius,
    scanlines: scanlines ?? this.scanlines,
    scanlinePitch: scanlinePitch ?? this.scanlinePitch,
    tint: tint ?? this.tint,
    vignette: vignette ?? this.vignette,
  );

  /// Between [a] and [b] at [t].
  static TermCrt lerp(TermCrt a, TermCrt b, double t) => TermCrt(
    glow: ui.lerpDouble(a.glow, b.glow, t)!,
    glowRadius: ui.lerpDouble(a.glowRadius, b.glowRadius, t)!,
    scanlines: ui.lerpDouble(a.scanlines, b.scanlines, t)!,
    scanlinePitch: t < 0.5 ? a.scanlinePitch : b.scanlinePitch,
    tint: a.tint == null && b.tint == null
        ? null
        : Color.lerp(
            a.tint ?? const Color(0xFFFFFFFF),
            b.tint ?? const Color(0xFFFFFFFF),
            t,
          ),
    vignette: ui.lerpDouble(a.vignette, b.vignette, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is TermCrt &&
      other.glow == glow &&
      other.glowRadius == glowRadius &&
      other.scanlines == scanlines &&
      other.scanlinePitch == scanlinePitch &&
      other.tint == tint &&
      other.vignette == vignette;

  @override
  int get hashCode =>
      Object.hash(glow, glowRadius, scanlines, scanlinePitch, tint, vignette);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('glow', glow, defaultValue: 0))
      ..add(DoubleProperty('glowRadius', glowRadius, defaultValue: 3))
      ..add(DoubleProperty('scanlines', scanlines, defaultValue: 0))
      ..add(DoubleProperty('scanlinePitch', scanlinePitch, defaultValue: 3))
      ..add(ColorProperty('tint', tint, defaultValue: null))
      ..add(DoubleProperty('vignette', vignette, defaultValue: 0));
  }
}
