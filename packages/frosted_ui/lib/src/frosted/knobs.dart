// The theme-wide knobs: the stroke widths, density and the controls' heights. Each is the look's own by default, so a theme that sets none
// draws Frosted as it was designed.
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The widths of lines.
abstract final class FrostedStrokes {
  /// The line between rows, or inside a control: 1.
  static const double hairline = 1;

  /// The line round a surface: 1.
  static const double regular = 1;

  /// The ring of the keyboard focus: 2.
  static const double heavy = 2;
}

/// How close the controls are, like Material's `VisualDensity`. A step of
/// [vertical] changes the height of controls and rows by 4, and a step of
/// [horizontal] the padding at each side by 2.
///
/// [comfortable] is one step closer than [standard], and [compact] two. Tap
/// targets for a finger keep their size. `FrostedHost.density` sets it for
/// light and dark mode.
///
/// ```dart
/// final theme = FrostedThemeData.opal().copyWith(
///   density: FrostedDensity.compact,
/// );
/// ```
@immutable
class FrostedDensity with Diagnosticable {
  /// A density in steps from [standard]. As in Flutter they usually go from -4
  /// to 4.
  const FrostedDensity({this.horizontal = 0, this.vertical = 0});

  /// The default: no steps.
  static const FrostedDensity standard = FrostedDensity();

  /// One step closer: controls are 4 lower.
  static const FrostedDensity comfortable = FrostedDensity(
    horizontal: -1,
    vertical: -1,
  );

  /// Two steps closer: controls are 8 lower and have 4 less padding at each
  /// side.
  static const FrostedDensity compact = FrostedDensity(
    horizontal: -2,
    vertical: -2,
  );

  /// [compact] on macOS, Windows and Linux, and [standard] elsewhere, as
  /// Flutter's `VisualDensity.adaptivePlatformDensity`.
  static FrostedDensity get adaptivePlatformDensity =>
      switch (defaultTargetPlatform) {
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux => compact,
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.fuchsia => standard,
      };

  /// The steps for the padding at the sides.
  final double horizontal;

  /// The steps for the height.
  final double vertical;

  /// What is added to the height of a control.
  double get heightDelta => vertical * 4;

  /// What is added to the padding at each side.
  double get paddingDelta => horizontal * 2;

  /// This [height] at this density, but at least [least].
  double height(double height, {double least = 16}) =>
      math.max(least, height + heightDelta);

  /// This [padding] at this density, but at least [least] at the sides.
  EdgeInsets padding(EdgeInsets padding, {double least = 4}) {
    if (horizontal == 0 && vertical == 0) return padding;
    double h(double v) => math.max(math.min(least, v), v + paddingDelta);
    double v(double x) => math.max(math.min(least / 2, x), x + vertical);
    return EdgeInsets.fromLTRB(
      h(padding.left),
      v(padding.top),
      h(padding.right),
      v(padding.bottom),
    );
  }

  /// A copy with the given values.
  FrostedDensity copyWith({double? horizontal, double? vertical}) =>
      FrostedDensity(
        horizontal: horizontal ?? this.horizontal,
        vertical: vertical ?? this.vertical,
      );

  /// Between [a] and [b].
  static FrostedDensity lerp(FrostedDensity a, FrostedDensity b, double t) =>
      identical(a, b)
      ? a
      : FrostedDensity(
          horizontal: lerpDouble(a.horizontal, b.horizontal, t)!,
          vertical: lerpDouble(a.vertical, b.vertical, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is FrostedDensity &&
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

/// The three heights of controls. Every control uses one of them, so a field, a
/// select and a button in a row are equally high.
///
/// The density changes all three ([atDensity]). Tap targets for a finger keep
/// their size.
///
/// ```dart
/// final theme = FrostedThemeData(
///   controlHeights: const FrostedControlHeights(medium: 40),
/// );
/// ```
@immutable
class FrostedControlHeights with Diagnosticable {
  /// The heights at [FrostedDensity.standard].
  const FrostedControlHeights({
    this.small = 32,
    this.medium = 44,
    this.large = 48,
  });

  /// The default: 32, 44 and 48.
  static const FrostedControlHeights look = FrostedControlHeights();

  /// For a small button, a small icon button and a chip.
  final double small;

  /// For a button, an icon button, a field, a select, a segmented control and
  /// the row of a menu.
  final double medium;

  /// For a wide button and a large icon button.
  final double large;

  /// The heights at this [density], each at least 16. On a desktop the default
  /// ones are 24, 36 and 40.
  FrostedControlHeights atDensity(FrostedDensity density) =>
      density.vertical == 0
      ? this
      : FrostedControlHeights(
          small: density.height(small),
          medium: density.height(medium),
          large: density.height(large),
        );

  /// A copy with the given values.
  FrostedControlHeights copyWith({
    double? small,
    double? medium,
    double? large,
  }) => FrostedControlHeights(
    small: small ?? this.small,
    medium: medium ?? this.medium,
    large: large ?? this.large,
  );

  /// Between [a] and [b].
  static FrostedControlHeights lerp(
    FrostedControlHeights a,
    FrostedControlHeights b,
    double t,
  ) => identical(a, b)
      ? a
      : FrostedControlHeights(
          small: lerpDouble(a.small, b.small, t)!,
          medium: lerpDouble(a.medium, b.medium, t)!,
          large: lerpDouble(a.large, b.large, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is FrostedControlHeights &&
      other.small == small &&
      other.medium == medium &&
      other.large == large;

  @override
  int get hashCode => Object.hash(small, medium, large);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('small', small, defaultValue: 32))
      ..add(DoubleProperty('medium', medium, defaultValue: 44))
      ..add(DoubleProperty('large', large, defaultValue: 48));
  }
}
