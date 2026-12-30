/// The theme and the services of an app.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart'
    show RawMotionMode, RawMotionScope, RawPlatformScope;

import '../color.dart';
import '../parts/snack_host.dart';
import '../internal/tokens/behavior.g.dart';
import '../motion.dart';
import '../theme.dart';

/// Material 3 Expressive for an app that needs another app widget: its theme,
/// its background and its text style.
///
/// Put one around all pages, in the `builder` of that widget. An
/// [ExpressiveApp] has it already. It follows light and dark mode and high
/// contrast of the device.
class ExpressiveHost extends StatefulWidget {
  /// Gives [child] the theme.
  const ExpressiveHost({
    required this.child,
    this.theme,
    this.darkTheme,
    this.highContrastTheme,
    this.highContrastDarkTheme,
    this.brightness,
    this.platform,
    this.density,
    super.key,
  });

  /// The app.
  final Widget child;

  /// The light theme; the usual one when null.
  final ExpressiveThemeData? theme;

  /// The dark theme; the usual one when null.
  final ExpressiveThemeData? darkTheme;

  /// The light theme when the device asks for high contrast; [theme] when null.
  ///
  /// ```dart
  /// ExpressiveHost(
  ///   theme: ExpressiveThemeData.from(seed: brand),
  ///   highContrastTheme: ExpressiveThemeData.from(
  ///     seed: brand,
  ///     contrastLevel: 1,
  ///   ),
  ///   child: child,
  /// )
  /// ```
  final ExpressiveThemeData? highContrastTheme;

  /// The dark theme when the device asks for high contrast; [darkTheme] when
  /// null.
  final ExpressiveThemeData? highContrastDarkTheme;

  /// Light or dark; when null, as on the device.
  final Brightness? brightness;

  /// The platform whose behaviour to follow, for page transitions, back
  /// gestures and text selection; the device's when null. Useful for a preview.
  ///
  /// ```dart
  /// ExpressiveHost(platform: TargetPlatform.iOS, child: child)
  /// ```
  final TargetPlatform? platform;

  /// How tight the controls are, in both modes; when null, as in the theme.
  ///
  /// ```dart
  /// ExpressiveHost(density: ExpressiveDensity.compact, child: child)
  /// ```
  final ExpressiveDensity? density;

  static Color _selectionOf(ExpressiveColorScheme c) => c.primary.withValues(
    alpha: ExpressiveHostBehavior.textSelectionBackgroundOpacity,
  );

  /// The style of Android's status bar that is readable over [theme].
  static SystemUiOverlayStyle systemBarsOf(ExpressiveThemeData theme) {
    final dark = theme.brightness == Brightness.dark;
    final transparent = theme.colors.surface.withValues(alpha: 0);
    return SystemUiOverlayStyle(
      statusBarColor: transparent,
      statusBarBrightness: theme.brightness,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: transparent,
      systemNavigationBarDividerColor: transparent,
      systemNavigationBarIconBrightness: dark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    );
  }

  /// The dark theme of the nearest host, for an [ExpressiveMediaTheme].
  static ExpressiveThemeData mediaThemeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ExpressiveHostDark>()?.dark ??
      ExpressiveThemeData.baseline(Brightness.dark);

  @override
  State<ExpressiveHost> createState() => _ExpressiveHostState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveThemeData?>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveThemeData?>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveThemeData?>(
          'highContrastTheme',
          highContrastTheme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveThemeData?>(
          'highContrastDarkTheme',
          highContrastDarkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Brightness?>(
          'brightness',
          brightness,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TargetPlatform?>('platform', platform, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<ExpressiveDensity?>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

/// Gives the dark theme to an [ExpressiveMediaTheme].
class _ExpressiveHostDark extends InheritedWidget {
  const _ExpressiveHostDark({required this.dark, required super.child});

  final ExpressiveThemeData dark;

  @override
  bool updateShouldNotify(_ExpressiveHostDark oldWidget) =>
      dark != oldWidget.dark;
}

/// The dark theme for a page over a video or a photo, in light mode too.
///
/// Put one around the whole page, so that its app bar and the status bar are
/// readable.
///
/// ```dart
/// ExpressiveMediaTheme(child: ExpressiveScaffold(title: Text('Reel'), body: reel))
/// ```
class ExpressiveMediaTheme extends StatelessWidget {
  /// Gives [child] the dark theme.
  const ExpressiveMediaTheme({required this.child, super.key});

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ExpressiveHost.mediaThemeOf(context);
    return ExpressiveTheme(
      data: theme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: ExpressiveHost.systemBarsOf(theme),
        child: child,
      ),
    );
  }
}

class _ExpressiveHostState extends State<ExpressiveHost> {
  /// Whether it has asked Android to draw behind the system bars.
  bool _edgeToEdge = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_edgeToEdge &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        context.getInheritedWidgetOfExactType<_ExpressiveHostDark>() == null) {
      _edgeToEdge = true;
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wanted =
        widget.brightness ??
        MediaQuery.maybePlatformBrightnessOf(context) ??
        Brightness.light;
    // The platform's high contrast picks the high-contrast pair, as
    // MaterialApp does; Baseline has its own, baked.
    final high = MediaQuery.maybeHighContrastOf(context) ?? false;
    ExpressiveThemeData fallback(Brightness brightness) =>
        ExpressiveThemeData.baseline(brightness, high ? 1 : 0);
    final density = widget.density;
    // The host's density over whichever theme it wears.
    ExpressiveThemeData dense(ExpressiveThemeData t) =>
        density == null ? t : t.copyWith(density: density);
    final dark = dense(
      (high ? widget.highContrastDarkTheme : null) ??
          widget.darkTheme ??
          fallback(Brightness.dark),
    );
    final theme = wanted == Brightness.dark
        ? dark
        : dense(
            (high ? widget.highContrastTheme : null) ??
                widget.theme ??
                fallback(Brightness.light),
          );
    // Behaviour follows the platform in force (the device's) unless the host
    // is given one (a preview's register).
    final platform = widget.platform ?? RawPlatformScope.of(context);
    // Reduce Motion cuts, as Compose does when the platform turns
    // animations off and as Material's parts take no time under
    // MediaQuery.disableAnimations: below the host every spring lands at
    // once, ui_core's parts' too. Always a scope, so a change of the
    // setting keeps the app's state.
    final motion = RawMotionScope.of(context) == RawMotionMode.full
        ? RawMotionMode.full
        : RawMotionMode.off;
    // Light to dark (or a new palette) springs: the whole theme lerps on the
    // default effects spring, as AnimatedExpressiveTheme does, so every
    // colour cross-fades from where it is.
    return RawMotionScope(
      mode: motion,
      child: _ExpressiveHostDark(
        dark: dark,
        child: ExpressiveSpringTween<ExpressiveThemeData>(
          value: theme,
          motion: ExpressiveMotionKey.defaultEffects,
          lerp: ExpressiveThemeData.lerp,
          builder: (context, theme, child) {
            final c = theme.colors;
            return RawPlatformScope(
              platform: platform,
              child: ExpressiveTheme(
                data: theme,
                child: AnnotatedRegion<SystemUiOverlayStyle>(
                  value: ExpressiveHost.systemBarsOf(theme),
                  child: ColoredBox(
                    color: c.surface,
                    child: DefaultSelectionStyle(
                      cursorColor: c.primary,
                      selectionColor: ExpressiveHost._selectionOf(c),
                      child: DefaultTextStyle(
                        style: theme.type.bodyLarge.copyWith(
                          color: c.onSurface,
                        ),
                        child: IconTheme(
                          data: IconThemeData(color: c.onSurface),
                          child: child!,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
          // The snackbars, under the theme, over the app.
          child: ExpressiveSnackBarHost(child: widget.child),
        ),
      ),
    );
  }
}
