// The look's density: Flutter's four-pixel steps and Flutter's names for
// them, in the look's own type. Flutter's VisualDensity is Material's
// (material/theme_data.dart), so a look that is free of Material types
// cannot take it, and an app on another Material could not pass its own.
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// How tight the controls are.
///
/// ```dart
/// ExpressiveThemeData.baseline().copyWith(density: ExpressiveDensity.compact)
/// ```
@immutable
class ExpressiveDensity with Diagnosticable {
  /// A density with these steps; 0 is the usual size, and a negative number is
  /// tighter.
  const ExpressiveDensity({this.horizontal = 0, this.vertical = 0});

  /// The steps for widths.
  final double horizontal;

  /// The steps for heights.
  final double vertical;

  /// The usual sizes, for touch.
  static const standard = ExpressiveDensity();

  /// One step tighter.
  static const comfortable = ExpressiveDensity(horizontal: -1, vertical: -1);

  /// Two steps tighter, the default on a desktop.
  static const compact = ExpressiveDensity(horizontal: -2, vertical: -2);

  /// The default for [platform]: [compact] on macOS, Windows and Linux,
  /// [standard] on the others.
  static ExpressiveDensity defaultDensityForPlatform(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux => compact,
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.fuchsia => standard,
      };

  /// The default for the platform the app runs on, also in a browser.
  static ExpressiveDensity get adaptivePlatformDensity =>
      defaultDensityForPlatform(defaultTargetPlatform);

  /// A width at this density, not below [minimum].
  double width(double own, {double minimum = 24}) =>
      (own + horizontal * 4).clamp(minimum, double.infinity);

  /// A height at this density, not below [minimum].
  double height(double own, {double minimum = 24}) =>
      (own + vertical * 4).clamp(minimum, double.infinity);

  /// The padding [own] at this density.
  EdgeInsets padding(EdgeInsets own) => EdgeInsets.fromLTRB(
    (own.left + horizontal * 2).clamp(0, double.infinity),
    (own.top + vertical * 2).clamp(0, double.infinity),
    (own.right + horizontal * 2).clamp(0, double.infinity),
    (own.bottom + vertical * 2).clamp(0, double.infinity),
  );

  /// A copy with some of the steps replaced.
  ExpressiveDensity copyWith({double? horizontal, double? vertical}) =>
      ExpressiveDensity(
        horizontal: horizontal ?? this.horizontal,
        vertical: vertical ?? this.vertical,
      );

  /// The density between [a] and [b], where 0 is [a] and 1 is [b].
  static ExpressiveDensity lerp(
    ExpressiveDensity a,
    ExpressiveDensity b,
    double t,
  ) => ExpressiveDensity(
    horizontal: lerpDouble(a.horizontal, b.horizontal, t)!,
    vertical: lerpDouble(a.vertical, b.vertical, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is ExpressiveDensity &&
      other.horizontal == horizontal &&
      other.vertical == vertical;

  @override
  int get hashCode => Object.hash(horizontal, vertical);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('horizontal', horizontal, defaultValue: 0))
      ..add(DoubleProperty('vertical', vertical, defaultValue: 0));
  }
}
