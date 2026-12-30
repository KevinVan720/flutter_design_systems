import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../toast/toast.dart';
import 'routes.dart';

/// Sets up Civic above an app's navigator: the theme, the page colour, toasts
/// and the status bar. [CivicApp] already has one; in another app, put it in
/// the `builder`.
///
/// It follows the system's light or dark setting unless [brightness] is set,
/// and animates the change.
///
/// In a `MaterialApp`, set [civicPageTransitions] too.
///
/// ```dart
/// WidgetsApp.router(
///   color: const Color(0xFF0F4C81),
///   routerConfig: router,
///   builder: (context, child) => CivicHost(child: child!),
/// )
/// ```
class CivicHost extends StatelessWidget {
  /// Sets up Civic for [child].
  const CivicHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.palette,
    this.brightness,
    this.platform,
  });

  /// The app's navigator, the `child` that `builder` gets.
  final Widget child;

  /// The theme in light mode; the one of [palette] when null.
  final CivicThemeData? theme;

  /// The theme in dark mode; the one of [palette] when null.
  final CivicThemeData? darkTheme;

  /// The colours for a theme that is null; Civic's own blue when null.
  final RawNamedPalette? palette;

  /// Light or dark mode; the system's setting when null.
  final Brightness? brightness;

  /// The platform whose behaviour to follow, for scrolling, text selection and
  /// page transitions; the device's when null. Useful for a preview.
  final TargetPlatform? platform;

  // Civic's own themes, made once; an app's own palette's are made as it is
  // given.
  static final Map<Brightness, CivicThemeData> _made = {};

  static CivicThemeData _themeFor(
    RawNamedPalette? palette,
    Brightness brightness,
  ) => palette == null || palette == CivicThemeData.defaultPalette
      ? _made.putIfAbsent(
          brightness,
          () => brightness == Brightness.dark
              ? CivicThemeData.dark()
              : CivicThemeData.light(),
        )
      : CivicThemeData.fromPalette(palette, brightness);

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final t = wanted == Brightness.dark
        ? darkTheme ?? _themeFor(palette, Brightness.dark)
        : theme ?? _themeFor(palette, Brightness.light);
    final Widget host = AnimatedCivicTheme(
      data: t,
      child: CivicToaster(
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: t.isDark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          // The ground blends with the theme.
          child: _Ground(child: child),
        ),
      ),
    );
    final platform = this.platform;
    return platform == null
        ? host
        : RawPlatformScope(platform: platform, child: host);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawNamedPalette>(
          'palette',
          palette,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        EnumProperty<TargetPlatform>('platform', platform, defaultValue: null),
      );
  }
}

// The page's ground in the theme in force, as it blends.
class _Ground extends StatelessWidget {
  const _Ground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: context.civicTheme.background, child: child);
}
