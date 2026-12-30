import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawKeySignsFamily, rawWithKeySigns;

import '../grid/grid.dart';
import 'fonts.dart';
import 'theme.dart' show PixelThemeData;

TextStyle _style(PixelFace face, int scale, {bool tight = false}) {
  final line = tight ? face.tightLine : face.line;
  return TextStyle(
    fontFamily: pixelRegisteredFamily(face.family),
    fontFamilyFallback: rawWithKeySigns(face.fallback),
    fontSize: face.em * scale * PixelGrid.defaultArtPixel,
    height: line / face.em,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    fontFeatures: const [FontFeature.disable('kern')],
  );
}

/// Pixel's text styles, in six roles.
///
/// The sizes here are for art pixels of 2 logical pixels. [PixelTheme.of] gives
/// them in the size for the screen and for the user's text size, in steps of
/// whole pixels, so that the letters stay sharp.
///
/// A style in a typeface of your own can have any size. Give yours to
/// [PixelThemeData.textTheme].
///
/// ```dart
/// Text('Due today', style: PixelTheme.of(context).textTheme.label)
/// ```
///
/// {@category Text}
@immutable
class PixelTextTheme with Diagnosticable {
  /// Text styles with every value given.
  const PixelTextTheme({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.label,
    required this.caption,
  });

  /// Pixel's own text styles.
  factory PixelTextTheme.standard() => PixelTextTheme(
    display: _style(PixelFace.twelve, 2),
    headline: _style(PixelFace.ten, 2),
    title: _style(PixelFace.twelve, 1),
    body: _style(PixelFace.ten, 1),
    label: _style(PixelFace.ten, 1, tight: true),
    caption: _style(PixelFace.ten, 1, tight: true),
  );

  /// Text styles in [family], a typeface of your own. It doesn't have to be a
  /// pixel font.
  factory PixelTextTheme.plain(String family, {String? package}) {
    TextStyle plain(double size, double line, [FontWeight? weight]) =>
        TextStyle(
          // Under its registered name and with no `package:`: a style keeps its
          // package under another (TextStyle.merge), which would put it before
          // an app's own family.
          fontFamily: pixelRegisteredFamily(family, package: package),
          fontSize: size,
          fontWeight: weight,
          height: line / size,
          leadingDistribution: TextLeadingDistribution.even,
        );
    return PixelTextTheme(
      display: plain(36, 48, FontWeight.w700),
      headline: plain(28, 40, FontWeight.w700),
      title: plain(18, 28, FontWeight.w600),
      body: plain(15, 24),
      label: plain(14, 20, FontWeight.w500),
      caption: plain(13, 20),
    );
  }

  /// The largest text, such as the headline of a page or a large number.
  final TextStyle display;

  /// The title of a page.
  final TextStyle headline;

  /// The title of a dialog or a section.
  final TextStyle title;

  /// Running text.
  final TextStyle body;

  /// The text of buttons, tabs and other controls.
  final TextStyle label;

  /// Small text, such as a help text, a caption or a count.
  final TextStyle caption;

  /// A copy with the given styles replaced.
  PixelTextTheme copyWith({
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? caption,
  }) => PixelTextTheme(
    display: display ?? this.display,
    headline: headline ?? this.headline,
    title: title ?? this.title,
    body: body ?? this.body,
    label: label ?? this.label,
    caption: caption ?? this.caption,
  );

  /// A copy with [color], and with [fontFamilyFallback] as the fonts for
  /// letters that Pixel's don't have, such as Chinese, Japanese or Korean ones.
  ///
  /// ```dart
  /// PixelThemeData.light().copyWith(
  ///   textTheme: PixelTextTheme.standard().apply(
  ///     fontFamilyFallback: const ['Noto Sans JP'],
  ///   ),
  /// )
  /// ```
  PixelTextTheme apply({Color? color, List<String>? fontFamilyFallback}) {
    TextStyle one(TextStyle s) =>
        s.copyWith(color: color, fontFamilyFallback: fontFamilyFallback);
    return PixelTextTheme(
      display: one(display),
      headline: one(headline),
      title: one(title),
      body: one(body),
      label: one(label),
      caption: one(caption),
    );
  }

  /// The styles in the size for [grid], [textScale] and [locale], as
  /// [PixelTheme.of] gives them.
  PixelTextTheme resolve(PixelGrid grid, double textScale, {Locale? locale}) {
    final tall = pixelTallScript(locale);
    TextStyle one(TextStyle s) => _resolve(s, grid, textScale, locale, tall);
    return PixelTextTheme(
      display: one(display),
      headline: one(headline),
      title: one(title),
      body: one(body),
      label: one(label),
      caption: one(caption),
    );
  }

  static TextStyle _resolve(
    TextStyle s,
    PixelGrid grid,
    double textScale,
    Locale? locale,
    bool tall,
  ) {
    final face = PixelFace.ofFamily(s.fontFamily);
    if (face == null) {
      return s.copyWith(fontSize: (s.fontSize ?? 14) * textScale);
    }
    final pixels = ((s.fontSize ?? face.em * 2) / PixelGrid.defaultArtPixel)
        .round();
    final k = pixels ~/ face.em < 1 ? 1 : pixels ~/ face.em;
    final linePerK = (((s.height ?? face.line / face.em) * pixels) / k).round();
    final tight = linePerK < face.ascent + face.descent;
    // The face and multiple whose cap height is nearest this one's times the
    // scale, never smaller.
    var best = (face, k);
    if (textScale > 1.04) {
      final want = face.cap * k * textScale;
      var gap = double.infinity;
      for (final f in PixelFace.values) {
        for (var m = 1; m <= 8; m++) {
          final cap = f.cap * m;
          if (cap < face.cap * k) continue;
          final d = (cap - want).abs();
          if (d < gap - 1e-9) {
            gap = d;
            best = (f, m);
          }
        }
      }
    }
    final (f, m) = best;
    var line = tight ? f.tightLine : f.line;
    // Unifont's Arabic, Hebrew and Thai stand 16 of its pixels: their lines
    // take 18 (16 when tight), keeping the leading even.
    if (tall) line = tight ? 16 : 18;
    // The face's own Unifont grid first, then the style's own fallbacks (an
    // app's face for a script Pixel does not draw), less the grid of a face
    // the ladder left.
    final own = [
      for (final family in s.fontFamilyFallback ?? const <String>[])
        if (!_grids.contains(family) && family != rawKeySignsFamily) family,
    ];
    return s.copyWith(
      fontFamily: pixelRegisteredFamily(f.family),
      fontFamilyFallback: rawWithKeySigns([...f.fallback, ...own]),
      fontSize: f.em * m * grid.unit,
      height: line / f.em,
      letterSpacing: 0,
    );
  }

  static final Set<String> _grids = {
    for (final face in PixelFace.values) ...face.fallback,
  };

  /// [a] up to the middle, then [b].
  static PixelTextTheme lerp(PixelTextTheme a, PixelTextTheme b, double t) =>
      t < 0.5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is PixelTextTheme &&
      other.display == display &&
      other.headline == headline &&
      other.title == title &&
      other.body == body &&
      other.label == label &&
      other.caption == caption;

  @override
  int get hashCode =>
      Object.hash(display, headline, title, body, label, caption);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('display', display))
      ..add(DiagnosticsProperty<TextStyle>('title', title))
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('label', label));
  }
}
