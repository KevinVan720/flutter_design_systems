// The theme-wide knobs beside the shapes: the stroke scale, density and the typeface. Each falls back to the look's
// own when null, so a theme that sets none draws Neumorphism as it was designed.
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'helpers/fonts.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How much space the controls take, as `VisualDensity` is in Material. Each step of [vertical] changes the height of a
/// control by 4, and each step of [horizontal] the space at its sides by 2. The area that can be pressed stays as
/// large.
///
/// ```dart
/// final theme = NeumorphicThemeData.porcelain().copyWith(density: NeumorphicDensity.compact);
/// ```
@immutable
class NeumorphicDensity with Diagnosticable {
  /// A density with the given steps, usually from -4 to 4. Below 0 the controls are smaller, and above 0 larger.
  const NeumorphicDensity({this.horizontal = 0, this.vertical = 0});

  /// The default on a phone or a tablet.
  static const NeumorphicDensity standard = NeumorphicDensity();

  /// [compact] on macOS, Windows and Linux, and [standard] on a phone.
  static NeumorphicDensity get adaptivePlatformDensity =>
      switch (defaultTargetPlatform) {
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux => compact,
        _ => standard,
      };

  /// Controls 4 lower than with [standard].
  static const NeumorphicDensity comfortable = NeumorphicDensity(
    horizontal: -1,
    vertical: -1,
  );

  /// Controls 8 lower than with [standard], with 4 less space at each side.
  static const NeumorphicDensity compact = NeumorphicDensity(
    horizontal: -2,
    vertical: -2,
  );

  /// The steps for the space at the sides.
  final double horizontal;

  /// The steps for the height.
  final double vertical;

  /// What it adds to a control's height.
  double get heightDelta => vertical * 4;

  /// What it adds to a control's padding at each side.
  double get paddingDelta => horizontal * 2;

  /// [height] at this density, not below [least].
  double height(double height, {double least = 16}) =>
      math.max(least, height + heightDelta);

  /// [padding] at this density. It doesn't make a side smaller than [least].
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

  /// A copy with the given steps replaced.
  NeumorphicDensity copyWith({double? horizontal, double? vertical}) =>
      NeumorphicDensity(
        horizontal: horizontal ?? this.horizontal,
        vertical: vertical ?? this.vertical,
      );

  /// Between [a] and [b] at [t].
  static NeumorphicDensity lerp(
    NeumorphicDensity a,
    NeumorphicDensity b,
    double t,
  ) => identical(a, b)
      ? a
      : NeumorphicDensity(
          horizontal: lerpDouble(a.horizontal, b.horizontal, t)!,
          vertical: lerpDouble(a.vertical, b.vertical, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is NeumorphicDensity &&
      other.horizontal == horizontal &&
      other.vertical == vertical;

  @override
  int get hashCode => Object.hash(horizontal, vertical);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('horizontal', horizontal, defaultValue: 0));
    properties.add(DoubleProperty('vertical', vertical, defaultValue: 0));
  }
}

/// The fonts of a theme: [display] for titles and numbers, and [text] for everything else. Both are Manrope unless you
/// set your own.
///
/// ```dart
/// final theme = NeumorphicThemeData.porcelain().copyWith(
///   typeface: const NeumorphicTypeface.app(display: 'Brand Display', text: 'Brand Text'),
/// );
/// ```
@immutable
class NeumorphicTypeface with Diagnosticable {
  /// Neumorphism's fonts, except for those you give.
  const NeumorphicTypeface({
    this.display = 'Manrope',
    this.text = 'Manrope',
    this.displayPackage = neumorphicFontPackage,
    this.textPackage = neumorphicFontPackage,
    this.fallback = const [],
  });

  /// Your app's own fonts by family name, as declared in its pubspec.
  const NeumorphicTypeface.app({
    required this.display,
    required this.text,
    this.fallback = const [],
  }) : displayPackage = null,
       textPackage = null;

  /// Neumorphism's own font, Manrope.
  static const NeumorphicTypeface look = NeumorphicTypeface();

  /// The font for titles and numbers.
  final String display;

  /// The font for all other text.
  final String text;

  /// The package that [display] comes from; null for a font of your app.
  final String? displayPackage;

  /// The package that [text] comes from; null for a font of your app.
  final String? textPackage;

  /// The fonts for letters that the others don't have, such as Japanese ones.
  ///
  /// Name a font that your app loads later here too: on the web it is used only where a style names it.
  final List<String> fallback;

  /// A copy with the given values replaced.
  NeumorphicTypeface copyWith({
    String? display,
    String? text,
    List<String>? fallback,
  }) => NeumorphicTypeface(
    display: display ?? this.display,
    text: text ?? this.text,
    displayPackage: displayPackage,
    textPackage: textPackage,
    fallback: fallback ?? this.fallback,
  );

  /// [a] or [b]: it changes halfway.
  static NeumorphicTypeface lerp(
    NeumorphicTypeface a,
    NeumorphicTypeface b,
    double t,
  ) {
    if (identical(a, b)) return a;
    final faces = t < .5 ? a : b;
    return NeumorphicTypeface(
      display: faces.display,
      text: faces.text,
      displayPackage: faces.displayPackage,
      textPackage: faces.textPackage,
      fallback: faces.fallback,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NeumorphicTypeface &&
      other.display == display &&
      other.text == text &&
      other.displayPackage == displayPackage &&
      other.textPackage == textPackage &&
      listEquals(other.fallback, fallback);

  @override
  int get hashCode => Object.hash(
    display,
    text,
    displayPackage,
    textPackage,
    Object.hashAll(fallback),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('display', display));
    properties.add(StringProperty('text', text));
    properties.add(
      IterableProperty<String>('fallback', fallback, defaultValue: const []),
    );
  }
}
