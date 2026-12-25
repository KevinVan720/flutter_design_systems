import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/lights.dart';
import 'colors.dart';
import 'effects.dart';
import 'text_theme.dart';

/// Northern Lights' theme: its greys, its eight colours of light, how much of
/// them shows, and its type.
///
/// ```dart
/// AuroraApp(
///   theme: AuroraThemeData.light(),
///   darkTheme: AuroraThemeData.dark(effects: AuroraEffects.quiet),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class AuroraThemeData with Diagnosticable {
  /// Every value given.
  const AuroraThemeData({
    required this.colors,
    required this.textTheme,
    this.lights = AuroraLights.boreal,
    this.effects = AuroraEffects.full,
  });

  /// The look by night, its home.
  factory AuroraThemeData.dark({
    AuroraLights lights = AuroraLights.boreal,
    AuroraEffects effects = AuroraEffects.full,
    RawTypeface? typeface,
  }) => AuroraThemeData(
    colors: AuroraColors.dark,
    textTheme: AuroraTextTheme.from(AuroraColors.dark, typeface: typeface),
    lights: lights,
    effects: effects,
  );

  /// The look by day: colours lie on white as pigment.
  factory AuroraThemeData.light({
    AuroraLights lights = AuroraLights.boreal,
    AuroraEffects effects = AuroraEffects.full,
    RawTypeface? typeface,
  }) => AuroraThemeData(
    colors: AuroraColors.light,
    textTheme: AuroraTextTheme.from(AuroraColors.light, typeface: typeface),
    lights: lights,
    effects: effects,
  );

  /// The greys and inks.
  final AuroraColors colors;

  /// The type.
  final AuroraTextTheme textTheme;

  /// The eight colours that live in every edge.
  final AuroraLights lights;

  /// How much of the light shows; a value left null is [AuroraEffects.full]'s.
  final AuroraEffects effects;

  /// Whether this is the look by night.
  bool get isNight => colors.isNight;

  /// A copy with the values given changed.
  AuroraThemeData copyWith({
    AuroraColors? colors,
    AuroraTextTheme? textTheme,
    AuroraLights? lights,
    AuroraEffects? effects,
  }) => AuroraThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? this.textTheme,
    lights: lights ?? this.lights,
    effects: effects ?? this.effects,
  );

  @override
  bool operator ==(Object other) =>
      other is AuroraThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.lights == lights &&
      other.effects == effects;

  @override
  int get hashCode => Object.hash(colors, textTheme, lights, effects);
}

/// Gives a subtree Northern Lights' theme.
///
/// {@category Theme}
class AuroraTheme extends StatelessWidget {
  /// The look in [data] for [child].
  const AuroraTheme({super.key, required this.data, required this.child});

  /// The theme.
  final AuroraThemeData data;

  /// What wears it.
  final Widget child;

  static final AuroraThemeData _fallback = AuroraThemeData.dark();

  /// The theme above [context], or the one by night when there is none.
  static AuroraThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static AuroraThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AuroraScope>()?.theme.data;

  @override
  Widget build(BuildContext context) => _AuroraScope(
    theme: this,
    child: IconTheme(
      data: IconThemeData(color: data.colors.ink, size: 18),
      child: DefaultTextStyle(
        style: data.textTheme.body,
        child: RawTypefaceScope.merge(
          typefaces: [data.textTheme.typeface],
          child: child,
        ),
      ),
    ),
  );
}

class _AuroraScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _AuroraScope({required this.theme, required super.child});

  final AuroraTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      AuroraTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_AuroraScope old) => theme.data != old.theme.data;
}
