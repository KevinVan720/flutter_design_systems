/// Settings of the theme besides colours and corners: density, cards, dividers
/// and typefaces.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:ui_core/ui_core.dart';

import 'helpers/cap_label.dart';
import 'helpers/fonts.dart';

/// How tall and wide controls are, in steps like Flutter's `VisualDensity`:
/// each [vertical] step adds 2 to a control's height, each [horizontal] step 1
/// to its padding at both sides. Negative steps make it smaller.
///
/// The tap target keeps its minimum size at any density: 40 for a finger, 24
/// for a pointer. A list row is its own target, so it never gets lower than
/// that for a finger.
///
/// ```dart
/// final theme = MinimalThemeData.standard().copyWith(
///   density: MinimalDensity.compact,
/// );
/// ```
@immutable
class MinimalDensity with Diagnosticable {
  /// A density of the given steps; 0 is Minimal's own.
  const MinimalDensity({this.horizontal = 0, this.vertical = 0});

  /// Controls 32 high and rows 44, the default on touch.
  static const MinimalDensity standard = MinimalDensity();

  /// Controls 30 high and dense rows 34.
  static const MinimalDensity comfortable = MinimalDensity(
    horizontal: -1,
    vertical: -1,
  );

  /// Controls 28 high and dense rows 32, the default on a desktop.
  static const MinimalDensity compact = MinimalDensity(
    horizontal: -2,
    vertical: -2,
  );

  /// The default for [platform]: [compact] on macOS, Windows and Linux,
  /// [standard] on the others.
  static MinimalDensity defaultDensityForPlatform(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.fuchsia => standard,
        TargetPlatform.linux ||
        TargetPlatform.macOS ||
        TargetPlatform.windows => compact,
      };

  /// The default for the platform the app runs on, also in a browser.
  static MinimalDensity get adaptivePlatformDensity =>
      defaultDensityForPlatform(defaultTargetPlatform);

  /// The steps for padding at the sides.
  final double horizontal;

  /// The steps for height.
  final double vertical;

  /// A copy with the given steps replaced.
  MinimalDensity copyWith({double? horizontal, double? vertical}) =>
      MinimalDensity(
        horizontal: horizontal ?? this.horizontal,
        vertical: vertical ?? this.vertical,
      );

  /// What it adds to a control's height.
  double get heightDelta => vertical * 2;

  /// What it adds to a control's padding at each side.
  double get paddingDelta => horizontal;

  /// [height] at this density, not below [least].
  double height(double height, {double least = 20}) =>
      vertical == 0 ? height : math.max(least, height + heightDelta);

  /// [padding] at this density. It doesn't make a side smaller than [least].
  EdgeInsets padding(EdgeInsets padding, {double least = 4}) {
    if (horizontal == 0) return padding;
    double side(double v) => math.max(math.min(least, v), v + paddingDelta);
    return EdgeInsets.fromLTRB(
      side(padding.left),
      padding.top,
      side(padding.right),
      padding.bottom,
    );
  }

  /// Between [a] and [b] at [t].
  static MinimalDensity lerp(MinimalDensity a, MinimalDensity b, double t) =>
      identical(a, b)
      ? a
      : MinimalDensity(
          horizontal: lerpDouble(a.horizontal, b.horizontal, t)!,
          vertical: lerpDouble(a.vertical, b.vertical, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is MinimalDensity &&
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

/// How a [MinimalCard] stands out from the page: for every card in
/// [MinimalThemeData.cardTreatment], for one in its `treatment`.
///
/// ```dart
/// MinimalThemeData.standard().copyWith(cardTreatment: MinimalCardTreatment.raised)
/// ```
enum MinimalCardTreatment {
  /// A thin border, the default.
  outlined,

  /// A quiet grey background with a thin border, for something less important
  /// than the page.
  flat,

  /// A small shadow and no border.
  raised,

  /// A light tint of the accent colour and no border.
  tinted,

  /// A darker grey background with a thin border, in dark mode a lighter one.
  inset,
}

/// What separates the rows of a [MinimalListSection]: lines
/// ([MinimalDividers.rules]) or only space ([MinimalDividers.none]). Set it for
/// every section in [MinimalThemeData.dividers], for one in its `dividers`.
///
/// ```dart
/// MinimalThemeData.standard().copyWith(dividers: const MinimalDividers.none(gap: 8))
/// ```
@immutable
class MinimalDividers with Diagnosticable {
  /// A line under every row but the last. [indent] is its distance from the
  /// sides: `EdgeInsetsDirectional.only(start: 52)` starts it at the text,
  /// after an icon.
  const MinimalDividers.rules({this.indent = EdgeInsets.zero})
    : ruled = true,
      gap = 0;

  /// No lines, and [gap] between the rows.
  const MinimalDividers.none({this.gap = 0})
    : assert(gap >= 0),
      ruled = false,
      indent = EdgeInsets.zero;

  /// Lines from side to side, the default.
  static const MinimalDividers standard = MinimalDividers.rules();

  /// Whether there are lines between the rows.
  final bool ruled;

  /// How far the lines stay from the sides, when [ruled].
  final EdgeInsetsGeometry indent;

  /// The space between two rows, when not [ruled].
  final double gap;

  @override
  bool operator ==(Object other) =>
      other is MinimalDividers &&
      other.ruled == ruled &&
      other.indent == indent &&
      other.gap == gap;

  @override
  int get hashCode => Object.hash(ruled, indent, gap);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('ruled', value: ruled, ifTrue: 'rules', ifFalse: 'none'),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'indent',
          indent,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(DoubleProperty('gap', gap, defaultValue: 0));
  }
}

/// Minimal's two typefaces: [sans] for text, [mono] for numbers, times and
/// code. They are Geist and Geist Mono unless you set your own.
///
/// ```dart
/// final theme = MinimalThemeData.standard().copyWith(
///   typeface: MinimalTypeface.app(sans: 'Inter', mono: 'JetBrainsMono'),
/// );
/// ```
@immutable
class MinimalTypeface with Diagnosticable {
  /// Two typefaces; Geist and Geist Mono by default.
  const MinimalTypeface({this.sans = geist, this.mono = geistMono});

  /// Your app's own fonts by family name, as declared in its pubspec.
  /// [fallback] has the families for letters they lack.
  ///
  /// Text is centred by the height of its capitals, which ui_core knows for
  /// common typefaces. For another, give the default constructor a
  /// [RawTypeface] with its `capHeight`.
  MinimalTypeface.app({
    required String sans,
    required String mono,
    List<String> fallback = const [],
  }) : sans = RawTypeface(family: sans, fallback: fallback),
       mono = RawTypeface(family: mono, fallback: fallback);

  /// Geist, for text.
  static const RawTypeface geist = RawTypeface(
    family: 'Geist',
    package: minimalFontPackage,
    capHeight: minimalCapHeight,
  );

  /// Geist Mono, for numbers and code.
  static const RawTypeface geistMono = RawTypeface(
    family: 'GeistMono',
    package: minimalFontPackage,
    capHeight: minimalCapHeight,
  );

  /// Minimal's own: Geist and Geist Mono.
  static const MinimalTypeface look = MinimalTypeface();

  /// The typeface for text.
  final RawTypeface sans;

  /// The typeface for numbers, times and code. Choose one whose digits are
  /// equally wide.
  final RawTypeface mono;

  /// A copy with the given typefaces replaced.
  MinimalTypeface copyWith({RawTypeface? sans, RawTypeface? mono}) =>
      MinimalTypeface(sans: sans ?? this.sans, mono: mono ?? this.mono);

  /// A copy that takes letters it lacks from the families in [fallback], in
  /// order, before the platform's fonts: 'Noto Sans JP' for Japanese. It
  /// replaces the fallback set before.
  MinimalTypeface withFallback(List<String> fallback) => MinimalTypeface(
    sans: RawTypeface(
      family: sans.family,
      package: sans.package,
      fallback: fallback,
      capHeight: sans.capHeight,
    ),
    mono: RawTypeface(
      family: mono.family,
      package: mono.package,
      fallback: fallback,
      capHeight: mono.capHeight,
    ),
  );

  /// [a] or [b]: it changes halfway.
  static MinimalTypeface lerp(MinimalTypeface a, MinimalTypeface b, double t) =>
      t < .5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is MinimalTypeface && other.sans == sans && other.mono == mono;

  @override
  int get hashCode => Object.hash(sans, mono);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTypeface>('sans', sans, defaultValue: geist))
      ..add(
        DiagnosticsProperty<RawTypeface>('mono', mono, defaultValue: geistMono),
      );
  }
}
