// The theme-wide knobs beside the shape scheme: density and the typeface. Each falls back to the look's
// own when null, so a theme that sets none draws Comic as it was designed.
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:ui_core/ui_core.dart';

import 'fonts.dart';

/// How high the controls are, as with Flutter's [VisualDensity]: [standard],
/// [comfortable] or [compact].
///
/// The tap area stays the same at any density. Set one on a `ComicHost` or in a
/// theme.
///
/// ```dart
/// final theme = ComicThemeData.offset().copyWith(density: ComicDensity.compact);
/// ```
@immutable
class ComicDensity with Diagnosticable {
  /// A density with the given steps; 0 is the usual one.
  const ComicDensity({this.horizontal = 0, this.vertical = 0});

  /// The usual density, which has the most space of the three.
  static const ComicDensity standard = ComicDensity();

  /// Controls 4 lower, with 2 less padding at each side.
  static const ComicDensity comfortable = ComicDensity(
    horizontal: -1,
    vertical: -1,
  );

  /// Controls 8 lower, with 4 less padding at each side.
  static const ComicDensity compact = ComicDensity(
    horizontal: -2,
    vertical: -2,
  );

  /// The step for the padding at the sides, from -4 to 4. Each is 2 logical
  /// pixels.
  final double horizontal;

  /// The step for the height, from -4 to 4. Each is 4 logical pixels.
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
  ComicDensity copyWith({double? horizontal, double? vertical}) => ComicDensity(
    horizontal: horizontal ?? this.horizontal,
    vertical: vertical ?? this.vertical,
  );

  /// Between [a] and [b].
  static ComicDensity lerp(ComicDensity a, ComicDensity b, double t) =>
      identical(a, b)
      ? a
      : ComicDensity(
          horizontal: lerpDouble(a.horizontal, b.horizontal, t)!,
          vertical: lerpDouble(a.vertical, b.vertical, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is ComicDensity &&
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

/// Comic's two typefaces: [display] for titles, buttons and tabs, and [text]
/// for everything else.
///
/// For your own, declare the fonts in your app and load them before the first
/// frame. `RawTypeface.fromAsset` reads the height of the capital letters,
/// which puts labels in the middle of a control.
///
/// ```dart
/// final theme = ComicThemeData.offset().copyWith(
///   typeface: const ComicTypeface(display: ComicTypeface.shantellSans, text: ComicTypeface.shantellSans),
/// );
/// ```
@immutable
class ComicTypeface with Diagnosticable {
  /// Two typefaces; [bangers] and [shantellSans] by default.
  const ComicTypeface({this.display = bangers, this.text = shantellSans});

  /// Bangers, which comes with the package.
  static const RawTypeface bangers = RawTypeface(
    family: 'Bangers',
    package: comicFontPackage,
    capHeight: 0.721,
  );

  /// Shantell Sans, which comes with the package.
  static const RawTypeface shantellSans = RawTypeface(
    family: 'ShantellSans',
    package: comicFontPackage,
    capHeight: 0.700,
  );

  /// The two that come with the package.
  static const ComicTypeface look = ComicTypeface();

  /// The typeface for titles, buttons and tabs.
  final RawTypeface display;

  /// The typeface for everything else. It also shows letters that [display]
  /// doesn't have, when both are from the same package.
  final RawTypeface text;

  /// Both typefaces.
  List<RawTypeface> get typefaces => [display, text];

  /// A copy with the given typefaces replaced.
  ComicTypeface copyWith({RawTypeface? display, RawTypeface? text}) =>
      ComicTypeface(display: display ?? this.display, text: text ?? this.text);

  /// [a] or [b]: it changes halfway.
  static ComicTypeface lerp(ComicTypeface a, ComicTypeface b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return t < .5 ? a : b;
  }

  @override
  bool operator ==(Object other) =>
      other is ComicTypeface && other.display == display && other.text == text;

  @override
  int get hashCode => Object.hash(display, text);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTypeface>('display', display))
      ..add(DiagnosticsProperty<RawTypeface>('text', text));
  }
}

/// The sizes of Comic's spaces, for pages that fit its components.
///
/// ```dart
/// Padding(padding: const EdgeInsets.all(ComicSpace.near), child: Text('Issue 12'))
/// ```
abstract final class ComicSpace {
  /// 1 logical pixel.
  static const double hair = 1;

  /// 2 logical pixels.
  static const double fine = 2;

  /// 3 logical pixels.
  static const double nib = 3;

  /// 4, such as between an icon and its label.
  static const double tight = 4;

  /// 8, such as between a label and its field.
  static const double close = 8;

  /// 12, such as between the items of a list.
  static const double near = 12;

  /// 16, such as inside a panel.
  static const double gap = 16;

  /// 20, such as between the fields of a form.
  static const double wide = 20;

  /// 24, such as inside a dialog.
  static const double room = 24;

  /// 32, such as between the sections of a page.
  static const double tier = 32;

  /// 40, such as around the message of an empty page.
  static const double spread = 40;
}
