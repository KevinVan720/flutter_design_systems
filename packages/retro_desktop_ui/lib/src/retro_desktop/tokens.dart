import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// How much space there is in and between the components.
///
/// Use [standard], [comfortable] or [compact], or a factor of your own, such as `RetroDesktopDensity(1.5)`. A theme
/// takes [adaptivePlatformDensity] unless you set it. It never makes a button too small for a finger.
@immutable
class RetroDesktopDensity with Diagnosticable {
  /// The usual space times [share].
  const RetroDesktopDensity(this.share);

  /// The usual space.
  static const RetroDesktopDensity standard = RetroDesktopDensity(1);

  /// A fifth more space.
  static const RetroDesktopDensity comfortable = RetroDesktopDensity(1.2);

  /// A fifth less space.
  static const RetroDesktopDensity compact = RetroDesktopDensity(.8);

  /// What the usual space is multiplied by.
  final double share;

  double get _factor => share;

  /// [compact] on macOS, Windows and Linux, and [standard] on a phone.
  static RetroDesktopDensity get adaptivePlatformDensity =>
      switch (defaultTargetPlatform) {
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux => compact,
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.fuchsia => standard,
      };

  /// What space across is multiplied by.
  double get horizontal => _factor;

  /// What space up and down is multiplied by.
  double get vertical => _factor;

  /// [value] multiplied by this density, in whole pixels.
  EdgeInsets apply(EdgeInsetsGeometry value, TextDirection direction) {
    final resolved = value.resolve(direction);
    return EdgeInsets.fromLTRB(
      (resolved.left * horizontal).roundToDouble(),
      (resolved.top * vertical).roundToDouble(),
      (resolved.right * horizontal).roundToDouble(),
      (resolved.bottom * vertical).roundToDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopDensity && other.share == share;

  @override
  int get hashCode => share.hashCode;

  @override
  String toStringShort() => 'RetroDesktopDensity($share)';

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('share', share));
  }
}

/// The spaces that Retro Desktop's components use, for a layout of your own.
///
/// ```dart
/// Padding(padding: EdgeInsets.all(RetroDesktopSpacing.s6), child: child)
/// ```
abstract final class RetroDesktopSpacing {
  /// 1, the width of a line.
  static const double px = 1;

  /// 2.
  static const double s2 = 2;

  /// 4.
  static const double s4 = 4;

  /// 6.
  static const double s6 = 6;

  /// 8.
  static const double s8 = 8;

  /// 10.
  static const double s10 = 10;

  /// 12.
  static const double s12 = 12;

  /// 14.
  static const double s14 = 14;

  /// 16.
  static const double s16 = 16;

  /// 18.
  static const double s18 = 18;

  /// 20.
  static const double s20 = 20;

  /// 24.
  static const double s24 = 24;

  /// 32.
  static const double s32 = 32;

  /// 40.
  static const double s40 = 40;
}

/// How wide the lines of a theme are. Set others with `RetroDesktopThemeData(strokes: ...)`.
///
/// ```dart
/// const RetroDesktopStrokes(regular: 2, heavy: 3)
/// ```
@immutable
class RetroDesktopStrokes with Diagnosticable {
  /// The widths of the lines.
  const RetroDesktopStrokes({
    this.hairline = 1,
    this.regular = 1,
    this.heavy = 2,
  });

  /// Lines 1 and 2 wide.
  static const RetroDesktopStrokes standard = RetroDesktopStrokes();

  /// The width of thin lines, such as those between rows.
  final double hairline;

  /// The width of outlines.
  final double regular;

  /// The width of strong outlines, such as that of the main button.
  final double heavy;

  /// A copy with the given values replaced.
  RetroDesktopStrokes copyWith({
    double? hairline,
    double? regular,
    double? heavy,
  }) => RetroDesktopStrokes(
    hairline: hairline ?? this.hairline,
    regular: regular ?? this.regular,
    heavy: heavy ?? this.heavy,
  );

  /// Between [a] and [b] at [t].
  static RetroDesktopStrokes lerp(
    RetroDesktopStrokes a,
    RetroDesktopStrokes b,
    double t,
  ) => RetroDesktopStrokes(
    hairline: lerpDouble(a.hairline, b.hairline, t)!,
    regular: lerpDouble(a.regular, b.regular, t)!,
    heavy: lerpDouble(a.heavy, b.heavy, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopStrokes &&
      other.hairline == hairline &&
      other.regular == regular &&
      other.heavy == heavy;
  @override
  int get hashCode => Object.hash(hairline, regular, heavy);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('hairline', hairline, defaultValue: 1))
      ..add(DoubleProperty('regular', regular, defaultValue: 1))
      ..add(DoubleProperty('heavy', heavy, defaultValue: 2));
  }
}
