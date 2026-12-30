import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawLinearGradient, RawCorner, RawWholeLetters;

import '../../glyphs.dart';

import '../../chrome_metrics.dart';
import '../../parts/face.dart';
import '../../theme.dart';
import '../../parts/styled.dart';

/// The layouts of a [FrostedWordmark].
enum FrostedWordmarkForm {
  /// The name beside a mark.
  mark,

  /// Only the name.
  type,

  /// The name on a dark background.
  badge,
}

/// The name of an app, with a mark or with a [logo] of your own beside it, for
/// the top of the sidebar or for the title of a first page.
///
/// It becomes smaller when it doesn't fit. A screen reader reads only the name.
///
/// ```dart
/// FrostedWordmark('Harbor')
/// ```
///
/// ```dart
/// FrostedWordmark('Northlight', glyph: Icon(FrostedGlyphs.sparkles))
/// ```
///
/// ```dart
/// FrostedWordmark('Shelf', logo: FlutterLogo())
/// ```
class FrostedWordmark extends StatelessWidget {
  /// An app's [name].
  const FrostedWordmark(
    this.name, {
    this.form = FrostedWordmarkForm.mark,
    this.glyph = const Icon(FrostedGlyphs.triangle),
    this.logo,
    this.style,
    super.key,
  });

  /// The name.
  final String name;

  /// The layout.
  final FrostedWordmarkForm form;

  /// The icon on the mark.
  final Widget glyph;

  /// The logo of your app instead of the mark, 28 wide and high; null draws the
  /// mark with [glyph]. A screen reader doesn't read it.
  final Widget? logo;

  /// Its style, over [FrostedComponentThemes.mark], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.mark],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => Align(
    // The lockup stands at the start of a slot wider than it, in either
    // direction.
    alignment: AlignmentDirectional.centerStart,
    widthFactor: 1,
    heightFactor: 1,
    child: Directionality(
      // Figures, codes and marks read left to right in any language.
      textDirection: TextDirection.ltr,
      child: Builder(builder: _ltrBuild),
    ),
  );

  Widget _ltrBuild(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final word = name;
    final Widget mark = switch (form) {
      FrostedWordmarkForm.mark => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: FrostedChromeMetrics.brandGap,
        children: [
          if (logo case final logo?)
            SizedBox.square(
              dimension: FrostedChromeMetrics.inkMark,
              child: logo,
            )
          else
            FrostedMark(glyph: glyph),
          Flexible(
            child: RawWholeLetters(
              child: Text(
                word,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.wordmark,
              ),
            ),
          ),
        ],
      ),
      FrostedWordmarkForm.type => RawWholeLetters(
        child: Text(
          word,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.textTheme.wordmark,
        ),
      ),
      FrostedWordmarkForm.badge => FrostedGlass(
        material: FrostedMaterial.paint,
        radius: BorderRadius.circular(FrostedCorners.rFull),
        gradients: [t.colorScheme.buttonFill],
        sheen: t.colorScheme.buttonSheen,
        shadows: t.shadows.button,
        padding: const EdgeInsets.symmetric(
          horizontal: FrostedSpacing.s14,
          vertical: FrostedSpacing.s6,
        ),
        child: RawWholeLetters(
          child: Text(
            word,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.textTheme.wordmark.at(20).c(t.colorScheme.onButton),
          ),
        ),
      ),
    };
    return Semantics(label: name, excludeSemantics: true, child: mark);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('name', name))
      ..add(
        EnumProperty<FrostedWordmarkForm>(
          'form',
          form,
          defaultValue: FrostedWordmarkForm.mark,
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>(
          'glyph',
          glyph,
          defaultValue: FrostedGlyphs.triangle,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('logo', logo, defaultValue: null));
  }
}

/// The dark mark with a coloured icon, as beside the name of an app.
///
/// ```dart
/// FrostedMark(glyph: Icon(FrostedGlyphs.triangle))
/// ```
class FrostedMark extends StatelessWidget {
  /// A mark with a [glyph].
  const FrostedMark({
    this.glyph = const Icon(FrostedGlyphs.triangle),
    this.size = FrostedChromeMetrics.inkMark,
    this.style,
    super.key,
  });

  /// The icon.
  final Widget glyph;

  /// Its width and height; the corners and the icon follow.
  final double size;

  /// Its style, over [FrostedComponentThemes.mark], for its surface, its size,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.mark],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final k = size / FrostedChromeMetrics.inkMark;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: FrostedGlass(
          material: FrostedMaterial.paint,
          radius: BorderRadius.circular(
            t.corner(RawCorner.small, FrostedChromeMetrics.inkMarkRadius) * k,
          ),
          gradients: [t.colorScheme.buttonFill],
          sheen: t.colorScheme.buttonSheen,
          child: Center(
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              // The look's five spectrum hues, corner to corner (the
              // pearl card's rim is neutral; the mark keeps its colour).
              shaderCallback: (bounds) => RawLinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: t.glass.spectrumStops,
                stops: const [0, 0.35, 0.6, 0.82, 1],
              ).createShader(bounds),
              child: IconTheme.merge(
                data: IconThemeData(
                  size: FrostedChromeMetrics.inkMarkGlyph * k,
                  color: t.colorScheme.onButton,
                ),
                child: glyph,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        DiagnosticsProperty<Widget>(
          'glyph',
          glyph,
          defaultValue: FrostedGlyphs.triangle,
        ),
      )
      ..add(
        DoubleProperty(
          'size',
          size,
          defaultValue: FrostedChromeMetrics.inkMark,
        ),
      );
  }
}
