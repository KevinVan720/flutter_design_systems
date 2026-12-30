/// The fonts of a design system ([RawTypeface]), with what is needed to centre
/// text in them.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:flutter/widgets.dart';

import 'cap_center.dart';

/// The font family with the signs of keyboard shortcuts, such as ⌘, ⇧ and ↵,
/// for [TextStyle.fontFamilyFallback]. ui_core brings it for the web, where
/// many fonts don't have these signs; see [rawWithKeySigns].
///
/// {@category Styles & themes}
const String rawKeySignsFamily = 'packages/ui_core/RawKeySigns';

/// On the web, [families] with [rawKeySignsFamily] added at the end; on other
/// platforms [families] as they are.
///
/// Use it for the [TextStyle.fontFamilyFallback] of a design system's text
/// styles. [RawTypeface.apply] does it for you.
///
/// ```dart
/// TextStyle(
///   fontFamily: 'packages/planner_ui/Planner Sans',
///   fontFamilyFallback: rawWithKeySigns(null),
/// )
/// ```
///
/// {@category Styles & themes}
List<String>? rawWithKeySigns(List<String>? families) =>
    (debugRawKeySignsOverride ?? kIsWeb) &&
        !(families?.contains(rawKeySignsFamily) ?? false)
    ? [...?families, rawKeySignsFamily]
    : families;

/// Makes [rawWithKeySigns] act as on the web (true) or not (false) in a test;
/// null uses the real platform.
///
/// {@category Styles & themes}
bool? debugRawKeySignsOverride;

/// A font with all that a design system needs to know about it: its [family],
/// its [package], its [fallback] fonts and its [capHeight].
///
/// [apply] sets it on a [TextStyle]. Put it in a [RawTypefaceScope] so that
/// labels in it are centred.
///
/// ```dart
/// const RawTypeface(
///   family: 'Inter',
///   capHeight: 0.728,
/// ).apply(const TextStyle(fontSize: 14))
/// ```
///
/// {@category Styles & themes}
@immutable
class RawTypeface with Diagnosticable {
  /// The font [family], from [package] if given.
  const RawTypeface({
    this.family,
    this.package,
    this.fallback = const [],
    this.capHeight,
  });

  /// The font family as in the pubspec; null for the font of the platform.
  final String? family;

  /// The package that has the font; null for the app itself.
  final String? package;

  /// The font families for characters that [family] doesn't have, in order.
  final List<String> fallback;

  /// The height of the capital letters as a share of the font size, such as
  /// 0.7, to centre labels ([RawCapCenter]). Null uses the value ui_core knows
  /// for the family, if any. [fromAsset] reads it from the font file.
  final double? capHeight;

  /// The name for [TextStyle.fontFamily]: `packages/<package>/<family>` for a
  /// font from a package; null for the font of the platform.
  String? get fontFamily => switch ((family, package)) {
    (null, _) => null,
    (final family?, null) => family,
    (final family?, final package?) => 'packages/$package/$family',
  };

  /// [style] with this font. Everything else stays the same.
  ///
  /// Use this and not [TextStyle.copyWith], which gets the family's name wrong
  /// if the style's font is from another package. If [family] is null, the
  /// style keeps its font.
  TextStyle apply(TextStyle style) {
    final behind = rawWithKeySigns(
      fallback.isEmpty ? style.fontFamilyFallback : fallback,
    );
    if (fontFamily == null && listEquals(behind, style.fontFamilyFallback)) {
      return style;
    }
    return TextStyle(
      inherit: style.inherit,
      color: style.color,
      backgroundColor: style.backgroundColor,
      fontSize: style.fontSize,
      fontWeight: style.fontWeight,
      fontStyle: style.fontStyle,
      letterSpacing: style.letterSpacing,
      wordSpacing: style.wordSpacing,
      textBaseline: style.textBaseline,
      height: style.height,
      leadingDistribution: style.leadingDistribution,
      locale: style.locale,
      foreground: style.foreground,
      background: style.background,
      shadows: style.shadows,
      fontFeatures: style.fontFeatures,
      fontVariations: style.fontVariations,
      decoration: style.decoration,
      decorationColor: style.decorationColor,
      decorationStyle: style.decorationStyle,
      decorationThickness: style.decorationThickness,
      debugLabel: style.debugLabel,
      // Each already as a style names it, its package's prefix included.
      fontFamily: fontFamily ?? style.fontFamily,
      fontFamilyFallback: behind,
      overflow: style.overflow,
    );
  }

  /// Loads the font file [asset] and reads its [capHeight], which is null if
  /// the file doesn't have it.
  ///
  /// ```dart
  /// final face = await RawTypeface.fromAsset(
  ///   'assets/fonts/Mine-Regular.ttf',
  ///   family: 'Mine',
  /// );
  /// ```
  static Future<RawTypeface> fromAsset(
    String asset, {
    required String family,
    String? package,
    List<String> fallback = const [],
    AssetBundle? bundle,
  }) async {
    final bytes = await (bundle ?? rootBundle).load(asset);
    return RawTypeface(
      family: family,
      package: package,
      fallback: fallback,
      capHeight: RawCapCenter.capHeightFactorOf(bytes),
    );
  }

  /// [a] in the first half of [t], then [b].
  static RawTypeface lerp(RawTypeface a, RawTypeface b, double t) =>
      t < .5 ? a : b;

  /// Whether [fontFamily], from a [TextStyle], is this font, with or without
  /// its package.
  bool names(String? fontFamily) =>
      fontFamily == this.fontFamily ||
      (fontFamily != null && fontFamily == family);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawTypeface &&
          other.family == family &&
          other.package == package &&
          listEquals(other.fallback, fallback) &&
          other.capHeight == capHeight;

  @override
  int get hashCode =>
      Object.hash(family, package, Object.hashAll(fallback), capHeight);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('family', family, defaultValue: null))
      ..add(StringProperty('package', package, defaultValue: null))
      ..add(
        IterableProperty<String>(
          'fallback',
          fallback,
          defaultValue: const <String>[],
        ),
      )
      ..add(DoubleProperty('capHeight', capHeight, defaultValue: null));
  }
}

/// Tells the widgets below which fonts are used, so that labels in them are
/// centred ([RawCapCenter]).
///
/// A design system's theme has one. To add a font of your own, use [merge].
///
/// ```dart
/// RawTypefaceScope(
///   typefaces: const [RawTypeface(family: 'Mine', capHeight: 0.7)],
///   child: const Text('Save', style: TextStyle(fontFamily: 'Mine')),
/// )
/// ```
///
/// {@category Styles & themes}
class RawTypefaceScope extends InheritedWidget {
  /// The [typefaces] for the widgets below.
  const RawTypefaceScope({
    super.key,
    required this.typefaces,
    required super.child,
  });

  /// The fonts. If two have the same family, the first is used.
  final List<RawTypeface> typefaces;

  /// Adds [typefaces] to those of the scope above.
  ///
  /// ```dart
  /// RawTypefaceScope.merge(
  ///   typefaces: const [RawTypeface(family: 'Mine', capHeight: 0.7)],
  ///   child: const Text('Save'),
  /// )
  /// ```
  static Widget merge({
    Key? key,
    required List<RawTypeface> typefaces,
    required Widget child,
  }) => Builder(
    key: key,
    builder: (context) => RawTypefaceScope(
      typefaces: [...typefaces, ...?maybeOf(context)?.typefaces],
      child: child,
    ),
  );

  /// The nearest scope, or null.
  static RawTypefaceScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RawTypefaceScope>();

  /// The height of the capital letters of [fontFamily] in the nearest scope, or
  /// null if it isn't known.
  static double? capHeightOf(BuildContext context, String? fontFamily) =>
      capHeightIn(maybeOf(context)?.typefaces ?? const [], fontFamily);

  /// The height of the capital letters of [fontFamily] in [typefaces], or null
  /// if it isn't known.
  static double? capHeightIn(List<RawTypeface> typefaces, String? fontFamily) {
    for (final face in typefaces) {
      if (face.names(fontFamily) && face.capHeight != null) {
        return face.capHeight;
      }
    }
    return null;
  }

  @override
  bool updateShouldNotify(RawTypefaceScope oldWidget) =>
      !listEquals(oldWidget.typefaces, typefaces);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<RawTypeface>('typefaces', typefaces));
  }
}
