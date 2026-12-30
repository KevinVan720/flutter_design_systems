/// The colours of a theme, by their roles in Material.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'internal/tokens/keys.g.dart';

export 'internal/tokens/keys.g.dart' show ExpressiveColorRole;

/// The colours of a theme in light or dark mode, one for each role in Material.
@immutable
class ExpressiveColorScheme with Diagnosticable {
  /// Colours with every role given.
  const ExpressiveColorScheme({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.inversePrimary,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.onSurface,
    required this.surfaceVariant,
    required this.onSurfaceVariant,
    required this.surfaceTint,
    required this.inverseSurface,
    required this.inverseOnSurface,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.outline,
    required this.outlineVariant,
    required this.scrim,
    required this.surfaceBright,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.surfaceContainerLow,
    required this.surfaceContainerLowest,
    required this.surfaceDim,
    required this.primaryFixed,
    required this.primaryFixedDim,
    required this.onPrimaryFixed,
    required this.onPrimaryFixedVariant,
    required this.secondaryFixed,
    required this.secondaryFixedDim,
    required this.onSecondaryFixed,
    required this.onSecondaryFixedVariant,
    required this.tertiaryFixed,
    required this.tertiaryFixedDim,
    required this.onTertiaryFixed,
    required this.onTertiaryFixedVariant,
    required this.shadow,
  });

  /// Colours with each role from [of].
  factory ExpressiveColorScheme.fromRoles(
    Color Function(ExpressiveColorRole role) of, {
    required Color shadow,
  }) => ExpressiveColorScheme(
    primary: of(ExpressiveColorRole.primary),
    onPrimary: of(ExpressiveColorRole.onPrimary),
    primaryContainer: of(ExpressiveColorRole.primaryContainer),
    onPrimaryContainer: of(ExpressiveColorRole.onPrimaryContainer),
    inversePrimary: of(ExpressiveColorRole.inversePrimary),
    secondary: of(ExpressiveColorRole.secondary),
    onSecondary: of(ExpressiveColorRole.onSecondary),
    secondaryContainer: of(ExpressiveColorRole.secondaryContainer),
    onSecondaryContainer: of(ExpressiveColorRole.onSecondaryContainer),
    tertiary: of(ExpressiveColorRole.tertiary),
    onTertiary: of(ExpressiveColorRole.onTertiary),
    tertiaryContainer: of(ExpressiveColorRole.tertiaryContainer),
    onTertiaryContainer: of(ExpressiveColorRole.onTertiaryContainer),
    background: of(ExpressiveColorRole.background),
    onBackground: of(ExpressiveColorRole.onBackground),
    surface: of(ExpressiveColorRole.surface),
    onSurface: of(ExpressiveColorRole.onSurface),
    surfaceVariant: of(ExpressiveColorRole.surfaceVariant),
    onSurfaceVariant: of(ExpressiveColorRole.onSurfaceVariant),
    surfaceTint: of(ExpressiveColorRole.surfaceTint),
    inverseSurface: of(ExpressiveColorRole.inverseSurface),
    inverseOnSurface: of(ExpressiveColorRole.inverseOnSurface),
    error: of(ExpressiveColorRole.error),
    onError: of(ExpressiveColorRole.onError),
    errorContainer: of(ExpressiveColorRole.errorContainer),
    onErrorContainer: of(ExpressiveColorRole.onErrorContainer),
    outline: of(ExpressiveColorRole.outline),
    outlineVariant: of(ExpressiveColorRole.outlineVariant),
    scrim: of(ExpressiveColorRole.scrim),
    surfaceBright: of(ExpressiveColorRole.surfaceBright),
    surfaceContainer: of(ExpressiveColorRole.surfaceContainer),
    surfaceContainerHigh: of(ExpressiveColorRole.surfaceContainerHigh),
    surfaceContainerHighest: of(ExpressiveColorRole.surfaceContainerHighest),
    surfaceContainerLow: of(ExpressiveColorRole.surfaceContainerLow),
    surfaceContainerLowest: of(ExpressiveColorRole.surfaceContainerLowest),
    surfaceDim: of(ExpressiveColorRole.surfaceDim),
    primaryFixed: of(ExpressiveColorRole.primaryFixed),
    primaryFixedDim: of(ExpressiveColorRole.primaryFixedDim),
    onPrimaryFixed: of(ExpressiveColorRole.onPrimaryFixed),
    onPrimaryFixedVariant: of(ExpressiveColorRole.onPrimaryFixedVariant),
    secondaryFixed: of(ExpressiveColorRole.secondaryFixed),
    secondaryFixedDim: of(ExpressiveColorRole.secondaryFixedDim),
    onSecondaryFixed: of(ExpressiveColorRole.onSecondaryFixed),
    onSecondaryFixedVariant: of(ExpressiveColorRole.onSecondaryFixedVariant),
    tertiaryFixed: of(ExpressiveColorRole.tertiaryFixed),
    tertiaryFixedDim: of(ExpressiveColorRole.tertiaryFixedDim),
    onTertiaryFixed: of(ExpressiveColorRole.onTertiaryFixed),
    onTertiaryFixedVariant: of(ExpressiveColorRole.onTertiaryFixedVariant),
    shadow: shadow,
  );

  /// A copy with some of the colours replaced.
  ///
  /// ```dart
  /// context.expressiveTheme.colors.copyWith(primary: const Color(0xFF006A60))
  /// ```
  ExpressiveColorScheme copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? inversePrimary,
    Color? secondary,
    Color? onSecondary,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? tertiary,
    Color? onTertiary,
    Color? tertiaryContainer,
    Color? onTertiaryContainer,
    Color? background,
    Color? onBackground,
    Color? surface,
    Color? onSurface,
    Color? surfaceVariant,
    Color? onSurfaceVariant,
    Color? surfaceTint,
    Color? inverseSurface,
    Color? inverseOnSurface,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? onErrorContainer,
    Color? outline,
    Color? outlineVariant,
    Color? scrim,
    Color? surfaceBright,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? surfaceContainerHighest,
    Color? surfaceContainerLow,
    Color? surfaceContainerLowest,
    Color? surfaceDim,
    Color? primaryFixed,
    Color? primaryFixedDim,
    Color? onPrimaryFixed,
    Color? onPrimaryFixedVariant,
    Color? secondaryFixed,
    Color? secondaryFixedDim,
    Color? onSecondaryFixed,
    Color? onSecondaryFixedVariant,
    Color? tertiaryFixed,
    Color? tertiaryFixedDim,
    Color? onTertiaryFixed,
    Color? onTertiaryFixedVariant,
    Color? shadow,
  }) {
    final given = <ExpressiveColorRole, Color?>{
      ExpressiveColorRole.primary: primary,
      ExpressiveColorRole.onPrimary: onPrimary,
      ExpressiveColorRole.primaryContainer: primaryContainer,
      ExpressiveColorRole.onPrimaryContainer: onPrimaryContainer,
      ExpressiveColorRole.inversePrimary: inversePrimary,
      ExpressiveColorRole.secondary: secondary,
      ExpressiveColorRole.onSecondary: onSecondary,
      ExpressiveColorRole.secondaryContainer: secondaryContainer,
      ExpressiveColorRole.onSecondaryContainer: onSecondaryContainer,
      ExpressiveColorRole.tertiary: tertiary,
      ExpressiveColorRole.onTertiary: onTertiary,
      ExpressiveColorRole.tertiaryContainer: tertiaryContainer,
      ExpressiveColorRole.onTertiaryContainer: onTertiaryContainer,
      ExpressiveColorRole.background: background,
      ExpressiveColorRole.onBackground: onBackground,
      ExpressiveColorRole.surface: surface,
      ExpressiveColorRole.onSurface: onSurface,
      ExpressiveColorRole.surfaceVariant: surfaceVariant,
      ExpressiveColorRole.onSurfaceVariant: onSurfaceVariant,
      ExpressiveColorRole.surfaceTint: surfaceTint,
      ExpressiveColorRole.inverseSurface: inverseSurface,
      ExpressiveColorRole.inverseOnSurface: inverseOnSurface,
      ExpressiveColorRole.error: error,
      ExpressiveColorRole.onError: onError,
      ExpressiveColorRole.errorContainer: errorContainer,
      ExpressiveColorRole.onErrorContainer: onErrorContainer,
      ExpressiveColorRole.outline: outline,
      ExpressiveColorRole.outlineVariant: outlineVariant,
      ExpressiveColorRole.scrim: scrim,
      ExpressiveColorRole.surfaceBright: surfaceBright,
      ExpressiveColorRole.surfaceContainer: surfaceContainer,
      ExpressiveColorRole.surfaceContainerHigh: surfaceContainerHigh,
      ExpressiveColorRole.surfaceContainerHighest: surfaceContainerHighest,
      ExpressiveColorRole.surfaceContainerLow: surfaceContainerLow,
      ExpressiveColorRole.surfaceContainerLowest: surfaceContainerLowest,
      ExpressiveColorRole.surfaceDim: surfaceDim,
      ExpressiveColorRole.primaryFixed: primaryFixed,
      ExpressiveColorRole.primaryFixedDim: primaryFixedDim,
      ExpressiveColorRole.onPrimaryFixed: onPrimaryFixed,
      ExpressiveColorRole.onPrimaryFixedVariant: onPrimaryFixedVariant,
      ExpressiveColorRole.secondaryFixed: secondaryFixed,
      ExpressiveColorRole.secondaryFixedDim: secondaryFixedDim,
      ExpressiveColorRole.onSecondaryFixed: onSecondaryFixed,
      ExpressiveColorRole.onSecondaryFixedVariant: onSecondaryFixedVariant,
      ExpressiveColorRole.tertiaryFixed: tertiaryFixed,
      ExpressiveColorRole.tertiaryFixedDim: tertiaryFixedDim,
      ExpressiveColorRole.onTertiaryFixed: onTertiaryFixed,
      ExpressiveColorRole.onTertiaryFixedVariant: onTertiaryFixedVariant,
    };
    return ExpressiveColorScheme.fromRoles(
      (role) => given[role] ?? this.role(role),
      shadow: shadow ?? this.shadow,
    );
  }

  /// The colours between [a] and [b], where 0 is [a] and 1 is [b].
  static ExpressiveColorScheme lerp(
    ExpressiveColorScheme a,
    ExpressiveColorScheme b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return ExpressiveColorScheme.fromRoles(
      (role) => Color.lerp(a.role(role), b.role(role), t)!,
      shadow: Color.lerp(a.shadow, b.shadow, t)!,
    );
  }

  /// The main colour, for the most important actions and for active states.
  final Color primary;

  /// Text and icons on [primary].
  final Color onPrimary;

  /// A container in the main colour, such as the floating action button.
  final Color primaryContainer;

  /// Text and icons on [primaryContainer].
  final Color onPrimaryContainer;

  /// The main colour on [inverseSurface], such as the action of a snack bar.
  final Color inversePrimary;

  /// A colour for less important accents.
  final Color secondary;

  /// Text and icons on [secondary].
  final Color onSecondary;

  /// A container in the secondary colour, such as the selected destination and
  /// tonal buttons.
  final Color secondaryContainer;

  /// Text and icons on [secondaryContainer].
  final Color onSecondaryContainer;

  /// A second accent colour, beside [primary] and [secondary].
  final Color tertiary;

  /// Text and icons on [tertiary].
  final Color onTertiary;

  /// A container in the tertiary colour.
  final Color tertiaryContainer;

  /// Text and icons on [tertiaryContainer].
  final Color onTertiaryContainer;

  /// The page's background; the same as [surface] in Material 3.
  final Color background;

  /// Text and icons on [background].
  final Color onBackground;

  /// The background of a page.
  final Color surface;

  /// Text and icons on [surface] and its containers.
  final Color onSurface;

  /// A variant background; the same tone as [surfaceContainerHighest].
  final Color surfaceVariant;

  /// Secondary text and icons on [surface].
  final Color onSurfaceVariant;

  /// The tint of raised surfaces; the same as [primary].
  final Color surfaceTint;

  /// A surface that contrasts with [surface], such as a snack bar.
  final Color inverseSurface;

  /// Text and icons on [inverseSurface].
  final Color inverseOnSurface;

  /// The colour of errors.
  final Color error;

  /// Text and icons on [error].
  final Color onError;

  /// A container for errors.
  final Color errorContainer;

  /// Text and icons on [errorContainer].
  final Color onErrorContainer;

  /// Borders that matter, such as that of a text field.
  final Color outline;

  /// Dividers and borders that only decorate.
  final Color outlineVariant;

  /// The colour that dims the page behind a dialog.
  final Color scrim;

  /// The brightest surface, the same in light and dark mode.
  final Color surfaceBright;

  /// The usual container, such as the navigation bar.
  final Color surfaceContainer;

  /// A container one step stronger than [surfaceContainer].
  final Color surfaceContainerHigh;

  /// The strongest container.
  final Color surfaceContainerHighest;

  /// A container one step weaker than [surfaceContainer], such as a sheet.
  final Color surfaceContainerLow;

  /// The weakest container.
  final Color surfaceContainerLowest;

  /// The dimmest surface, the same in light and dark mode.
  final Color surfaceDim;

  /// A container in the main colour that is the same in light and dark mode.
  final Color primaryFixed;

  /// A stronger [primaryFixed].
  final Color primaryFixedDim;

  /// Text and icons on [primaryFixed] and [primaryFixedDim].
  final Color onPrimaryFixed;

  /// Less important text and icons on [primaryFixed] and [primaryFixedDim].
  final Color onPrimaryFixedVariant;

  /// A container in the secondary colour that is the same in light and dark
  /// mode.
  final Color secondaryFixed;

  /// A stronger [secondaryFixed].
  final Color secondaryFixedDim;

  /// Text and icons on [secondaryFixed] and [secondaryFixedDim].
  final Color onSecondaryFixed;

  /// Less important text and icons on [secondaryFixed] and [secondaryFixedDim].
  final Color onSecondaryFixedVariant;

  /// A container in the tertiary colour that is the same in light and dark
  /// mode.
  final Color tertiaryFixed;

  /// A stronger [tertiaryFixed].
  final Color tertiaryFixedDim;

  /// Text and icons on [tertiaryFixed] and [tertiaryFixedDim].
  final Color onTertiaryFixed;

  /// Less important text and icons on [tertiaryFixed] and [tertiaryFixedDim].
  final Color onTertiaryFixedVariant;

  /// The colour of shadows.
  final Color shadow;

  /// The colour of [role].
  Color role(ExpressiveColorRole role) => switch (role) {
    ExpressiveColorRole.background => background,
    ExpressiveColorRole.error => error,
    ExpressiveColorRole.errorContainer => errorContainer,
    ExpressiveColorRole.inverseOnSurface => inverseOnSurface,
    ExpressiveColorRole.inversePrimary => inversePrimary,
    ExpressiveColorRole.inverseSurface => inverseSurface,
    ExpressiveColorRole.onBackground => onBackground,
    ExpressiveColorRole.onError => onError,
    ExpressiveColorRole.onErrorContainer => onErrorContainer,
    ExpressiveColorRole.onPrimary => onPrimary,
    ExpressiveColorRole.onPrimaryContainer => onPrimaryContainer,
    ExpressiveColorRole.onPrimaryFixed => onPrimaryFixed,
    ExpressiveColorRole.onPrimaryFixedVariant => onPrimaryFixedVariant,
    ExpressiveColorRole.onSecondary => onSecondary,
    ExpressiveColorRole.onSecondaryContainer => onSecondaryContainer,
    ExpressiveColorRole.onSecondaryFixed => onSecondaryFixed,
    ExpressiveColorRole.onSecondaryFixedVariant => onSecondaryFixedVariant,
    ExpressiveColorRole.onSurface => onSurface,
    ExpressiveColorRole.onSurfaceVariant => onSurfaceVariant,
    ExpressiveColorRole.onTertiary => onTertiary,
    ExpressiveColorRole.onTertiaryContainer => onTertiaryContainer,
    ExpressiveColorRole.onTertiaryFixed => onTertiaryFixed,
    ExpressiveColorRole.onTertiaryFixedVariant => onTertiaryFixedVariant,
    ExpressiveColorRole.outline => outline,
    ExpressiveColorRole.outlineVariant => outlineVariant,
    ExpressiveColorRole.primary => primary,
    ExpressiveColorRole.primaryContainer => primaryContainer,
    ExpressiveColorRole.primaryFixed => primaryFixed,
    ExpressiveColorRole.primaryFixedDim => primaryFixedDim,
    ExpressiveColorRole.scrim => scrim,
    ExpressiveColorRole.secondary => secondary,
    ExpressiveColorRole.secondaryContainer => secondaryContainer,
    ExpressiveColorRole.secondaryFixed => secondaryFixed,
    ExpressiveColorRole.secondaryFixedDim => secondaryFixedDim,
    ExpressiveColorRole.surface => surface,
    ExpressiveColorRole.surfaceBright => surfaceBright,
    ExpressiveColorRole.surfaceContainer => surfaceContainer,
    ExpressiveColorRole.surfaceContainerHigh => surfaceContainerHigh,
    ExpressiveColorRole.surfaceContainerHighest => surfaceContainerHighest,
    ExpressiveColorRole.surfaceContainerLow => surfaceContainerLow,
    ExpressiveColorRole.surfaceContainerLowest => surfaceContainerLowest,
    ExpressiveColorRole.surfaceDim => surfaceDim,
    ExpressiveColorRole.surfaceTint => surfaceTint,
    ExpressiveColorRole.surfaceVariant => surfaceVariant,
    ExpressiveColorRole.tertiary => tertiary,
    ExpressiveColorRole.tertiaryContainer => tertiaryContainer,
    ExpressiveColorRole.tertiaryFixed => tertiaryFixed,
    ExpressiveColorRole.tertiaryFixedDim => tertiaryFixedDim,
  };

  /// The colour for text and icons on [color], when that is a container of this
  /// scheme; otherwise null.
  Color? contentColorFor(Color color) {
    for (final (container, content) in <(Color, Color)>[
      (primary, onPrimary),
      (secondary, onSecondary),
      (tertiary, onTertiary),
      (background, onBackground),
      (error, onError),
      (primaryContainer, onPrimaryContainer),
      (secondaryContainer, onSecondaryContainer),
      (tertiaryContainer, onTertiaryContainer),
      (errorContainer, onErrorContainer),
      (inverseSurface, inverseOnSurface),
      (surface, onSurface),
      (surfaceVariant, onSurfaceVariant),
      (surfaceBright, onSurface),
      (surfaceContainer, onSurface),
      (surfaceContainerHigh, onSurface),
      (surfaceContainerHighest, onSurface),
      (surfaceContainerLow, onSurface),
      (surfaceContainerLowest, onSurface),
      (surfaceDim, onSurface),
      (primaryFixed, onPrimaryFixed),
      (primaryFixedDim, onPrimaryFixed),
      (secondaryFixed, onSecondaryFixed),
      (secondaryFixedDim, onSecondaryFixed),
      (tertiaryFixed, onTertiaryFixed),
      (tertiaryFixedDim, onTertiaryFixed),
    ]) {
      if (container == color) return content;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is ExpressiveColorScheme &&
      other.shadow == shadow &&
      ExpressiveColorRole.values.every((key) => other.role(key) == role(key));

  @override
  int get hashCode =>
      Object.hash(shadow, Object.hashAll(ExpressiveColorRole.values.map(role)));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    for (final key in ExpressiveColorRole.values) {
      properties.add(ColorProperty(key.name, role(key)));
    }
    properties.add(ColorProperty('shadow', shadow));
  }
}
