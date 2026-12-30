import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../helpers/fonts.dart';
import '../component_themes.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'button.dart';

/// The folder with an app's own logos.
const String _appLogos = 'assets/logos/';

/// The folder with Minimal's logos, in the package or in an app that has its
/// own copy.
const String _kitLogos = minimalFontPackage == null
    ? _appLogos
    : 'packages/$minimalFontPackage/$_appLogos';

/// The logos of the package by name, for as long as the list of assets isn't
/// read.
const Map<String, String> _shippedMarks = <String, String>{
  'apple_mark': '${_kitLogos}apple_mark.png',
  'apple_mark_dark': '${_kitLogos}apple_mark_dark.png',
  'apple_mark_mask': '${_kitLogos}apple_mark_mask.png',
  'github_mark': '${_kitLogos}github_mark.png',
  'github_mark_dark': '${_kitLogos}github_mark_dark.png',
  'github_mark_mask': '${_kitLogos}github_mark_mask.png',
  'google_mark': '${_kitLogos}google_mark.png',
  'google_mark_mask': '${_kitLogos}google_mark_mask.png',
};

/// All logos by name for each asset bundle, read once. The app's own win over
/// the package's.
final Expando<Future<Map<String, String>>> _bundledLogos = Expando();

Future<Map<String, String>> _logoVocabulary(AssetBundle bundle) =>
    _bundledLogos[bundle] ??= AssetManifest.loadFromAssetBundle(bundle)
        .then((manifest) {
          final assets = manifest.listAssets();
          return {
            // The same folder twice when the app bundles the marks: the later entry wins.
            for (final dir in const [_kitLogos, _appLogos])
              for (final asset in assets)
                if (asset.startsWith(dir) &&
                    asset.endsWith('.png') &&
                    !asset.substring(dir.length).contains('/'))
                  asset.substring(dir.length, asset.length - 4): asset,
          };
        }, onError: (Object _) => _shippedMarks);

const Map<String, String> _providerNames = <String, String>{
  'apple': 'Apple',
  'google': 'Google',
  'github': 'GitHub',
  'microsoft': 'Microsoft',
  'gitlab': 'GitLab',
  'email': 'email',
  'sso': 'SSO',
};

String _providerName(String slug) =>
    _providerNames[slug] ??
    (slug.isEmpty ? '' : '${slug[0].toUpperCase()}${slug.substring(1)}');

/// A button to sign in with a provider, such as "Continue with Apple", with the
/// provider's logo.
///
/// The logos of `apple`, `google` and `github` are in the package. For another
/// provider put `<name>_mark.png` in `assets/logos/` of your app; without it,
/// the first letter shows. For dark mode add `<name>_mark_dark.png`, for a logo
/// in one colour `<name>_mark_mask.png`.
///
/// ```dart
/// MinimalSignInButton('apple', onPressed: signIn)
/// ```
class MinimalSignInButton extends StatelessWidget {
  /// A button to sign in with [provider].
  const MinimalSignInButton(
    this.provider, {
    super.key,
    this.onPressed,
    this.label,
    this.emphasis = false,
    this.expand = true,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The provider: `apple`, `google`, `github`, `email` or another name in
  /// small letters.
  final String provider;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The label; [MinimalLocalizations.continueWith] when null.
  final Widget? label;

  /// Whether it is the main one, in the accent colour.
  final bool emphasis;

  /// Whether it fills the width.
  final bool expand;

  /// The width and height of the logo.
  static const double markSize = 16;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// Its style, over [MinimalComponentThemes.secondaryButton], or
  /// [MinimalComponentThemes.primaryButton] with [emphasis]. `iconSize` is the
  /// logo's; `iconColor` only counts for a logo in one colour.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(
      [
        style,
        emphasis ? t.components.primaryButton : t.components.secondaryButton,
      ],
      {if (onPressed == null) WidgetState.disabled},
    );
    return MinimalButton(
      onPressed: onPressed,
      style: style,
      focusNode: focusNode,
      autofocus: autofocus,
      size: MinimalButtonSize.large,
      expand: expand,
      variant: emphasis
          ? MinimalButtonVariant.primary
          : MinimalButtonVariant.secondary,
      icon: _ProviderMark(
        provider,
        mono: emphasis,
        quiet: onPressed == null,
        color: so.iconColor ?? (emphasis ? t.primaryForeground : t.foreground),
        size: so.iconSize ?? markSize,
      ),
      child:
          label ??
          Text(
            MinimalLocalizations.of(context)
                .continueWith(_providerName(provider)),
          ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('provider', provider))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(FlagProperty('emphasis', value: emphasis, ifTrue: 'emphasis'))
      ..add(FlagProperty('expand', value: expand, ifFalse: 'expand: false'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A [MinimalSignInButton] for each of [providers], below each other.
///
/// ```dart
/// MinimalSignInStack(const ['apple', 'google', 'email'], onPressed: signIn)
/// ```
class MinimalSignInStack extends StatelessWidget {
  /// A button for each of [providers].
  const MinimalSignInStack(
    this.providers, {
    super.key,
    this.onPressed,
    this.leadWithFirst = false,
  });

  /// The providers, as in [MinimalSignInButton.provider].
  final List<String> providers;

  /// Called with the provider that is pressed; null disables all.
  final ValueChanged<String>? onPressed;

  /// Whether the first one is the main one, in the accent colour.
  final bool leadWithFirst;

  @override
  Widget build(BuildContext context) {
    final tap = onPressed;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, provider) in providers.indexed) ...[
          if (i > 0) const SizedBox.square(dimension: MinimalSpacing.s8),
          MinimalSignInButton(
            provider,
            emphasis: leadWithFirst && i == 0,
            onPressed: tap == null ? null : () => tap(provider),
          ),
        ],
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('providers', providers))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onPressed', onPressed),
      )
      ..add(
        FlagProperty(
          'leadWithFirst',
          value: leadWithFirst,
          ifTrue: 'leadWithFirst',
        ),
      );
  }
}

/// The logo of a provider: a picture, an envelope for `email`, or else the
/// first letter.
class _ProviderMark extends StatelessWidget {
  const _ProviderMark(
    this.slug, {
    required this.mono,
    required this.quiet,
    required this.color,
    required this.size,
  });

  final String slug;
  final bool mono;
  final double size;

  /// Whether the button is disabled: the logo then loses its colours.
  final bool quiet;
  final Color color;

  /// Turns a picture grey.
  static const ColorFilter _greys = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  /// The logo in [bundled], and whether it takes a colour; null when there is
  /// none.
  (String, bool)? _resolve(Map<String, String> bundled, {required bool dark}) {
    final base = '${slug}_mark';
    final mask = mono || quiet ? bundled['${base}_mask'] : null;
    if (mask != null) return (mask, true);
    if (mono) return null;
    for (final name in [if (dark) '${base}_dark', base]) {
      final key = bundled[name];
      if (key != null) return (key, false);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final size = this.size;
    if (slug == 'email') {
      return MinimalIcon(LucideIcons.mail, size: size, color: color);
    }
    final monogram = _Monogram(slug, color: color, size: size);
    return ExcludeSemantics(
      child: FutureBuilder<Map<String, String>>(
        future: _logoVocabulary(DefaultAssetBundle.of(context)),
        initialData: _shippedMarks,
        builder: (context, snapshot) {
          final cut = _resolve(
            snapshot.data ?? _shippedMarks,
            dark: !t.isLightAppearance,
          );
          if (cut == null) return monogram;
          final (key, tinted) = cut;
          final mark = Image.asset(
            key,
            height: size,
            width: size,
            fit: BoxFit.contain,
            color: tinted ? color : null,
            colorBlendMode: tinted ? BlendMode.srcIn : null,
            // A manifest that listed a file the bundle cannot load.
            errorBuilder: (context, error, stackTrace) => monogram,
          );
          return quiet && !tinted
              ? ColorFiltered(colorFilter: _greys, child: mark)
              : mark;
        },
      ),
    );
  }
}

/// The first letter of [slug] in a square.
class _Monogram extends StatelessWidget {
  const _Monogram(this.slug, {required this.color, required this.size});

  final String slug;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final size = this.size;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: minimalFrame(
        t.shapes.mark,
        side: minimalLineSide(color, t.hairline),
      ),
      child: Text(
        slug.isEmpty ? '' : slug[0].toUpperCase(),
        style: t.mono.c(color).copyWith(fontSize: 10, height: 1),
        textScaler: TextScaler.noScaling,
      ),
    );
  }
}
