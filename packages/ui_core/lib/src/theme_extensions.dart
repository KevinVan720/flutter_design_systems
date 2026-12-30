/// Your own values in the theme of a design system ([RawThemeExtension]), like
/// `ThemeData.extensions` in Material.
library;

import 'package:flutter/foundation.dart';

/// Your own values in the theme of a design system, such as a brand colour,
/// like Material's `ThemeExtension`.
///
/// Pass it to the theme's `extensions` and read it with
/// `extensions.get<Brand>()`. It is animated with the theme.
///
/// ```dart
/// class BrandGlow extends RawThemeExtension<BrandGlow> {
///   const BrandGlow({required this.glow});
///
///   final Color glow;
///
///   @override
///   BrandGlow copyWith({Color? glow}) => BrandGlow(glow: glow ?? this.glow);
///
///   @override
///   BrandGlow lerp(BrandGlow? other, double t) => other == null
///       ? this
///       : BrandGlow(glow: Color.lerp(glow, other.glow, t)!);
/// }
///
/// final extensions = RawThemeExtensions(const [
///   BrandGlow(glow: Color(0xFF00E5FF)),
/// ]);
/// final glow = extensions.get<BrandGlow>()?.glow;
/// ```
///
/// {@category Styles & themes}
abstract class RawThemeExtension<T extends RawThemeExtension<T>> {
  /// For subclasses.
  const RawThemeExtension();

  /// The type it is found by: [T].
  Object get type => T;

  /// A copy with the given fields replaced. Add the fields in your subclass.
  RawThemeExtension<T> copyWith();

  /// Blends this and [other]. [other] is null if the other theme has none;
  /// return this then.
  RawThemeExtension<T> lerp(covariant RawThemeExtension<T>? other, double t);
}

/// The [RawThemeExtension]s of a theme, one for each type.
///
/// {@category Styles & themes}
@immutable
class RawThemeExtensions with Diagnosticable {
  /// Holds [extensions]. If two have the same type, the later one is used.
  RawThemeExtensions([
    Iterable<RawThemeExtension<dynamic>> extensions = const [],
  ]) : _byType = Map.unmodifiable({
         for (final extension in extensions) extension.type: extension,
       });

  const RawThemeExtensions._(this._byType);

  /// No extensions.
  static const RawThemeExtensions empty = RawThemeExtensions._({});

  final Map<Object, RawThemeExtension<dynamic>> _byType;

  /// The extension of type [T], or null.
  T? get<T>() => _byType[T] as T?;

  /// All extensions.
  Iterable<RawThemeExtension<dynamic>> get values => _byType.values;

  /// Whether there are none.
  bool get isEmpty => _byType.isEmpty;

  /// A copy with the extensions of [other] added or replaced.
  RawThemeExtensions merge(RawThemeExtensions? other) {
    if (other == null || other.isEmpty) return this;
    if (isEmpty) return other;
    return RawThemeExtensions._(
      Map.unmodifiable({..._byType, ...other._byType}),
    );
  }

  /// Blends [a] and [b] type by type. An extension that is only in [b] is there
  /// from the start.
  static RawThemeExtensions lerp(
    RawThemeExtensions a,
    RawThemeExtensions b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return RawThemeExtensions._(
      Map.unmodifiable({
        for (final MapEntry(:key, :value) in a._byType.entries)
          key: value.lerp(b._byType[key], t),
        for (final MapEntry(:key, :value) in b._byType.entries)
          if (!a._byType.containsKey(key)) key: value,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawThemeExtensions && mapEquals(other._byType, _byType);

  @override
  int get hashCode => Object.hashAllUnordered(_byType.values);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      IterableProperty<RawThemeExtension<dynamic>>(
        'extensions',
        _byType.values,
        defaultValue: const <RawThemeExtension<dynamic>>[],
      ),
    );
  }
}
