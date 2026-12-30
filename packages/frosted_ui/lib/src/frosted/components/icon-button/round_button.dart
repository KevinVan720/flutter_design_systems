import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../chrome_metrics.dart';
import '../../parts/cut.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../internal/in_field.dart';
import '../../parts/styled.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../pressable/pressable.dart';

/// The sizes of a [FrostedIconButton], from the theme's
/// [FrostedControlHeights]. [diameter] is the size at standard density.
enum FrostedIconButtonSize {
  /// The medium height, 44 at standard density, for a top bar.
  regular(44, FrostedChromeMetrics.roundGlyph),

  /// The small height, 32 at standard density, for the header of a sheet.
  small(
    FrostedChromeMetrics.roundButtonSmall,
    FrostedChromeMetrics.roundGlyphSmall,
  ),

  /// The large height, 48 at standard density.
  large(FrostedChromeMetrics.stepper, FrostedChromeMetrics.roundGlyph);

  const FrostedIconButtonSize(this.diameter, this.glyph);

  /// The width at standard density with the default heights.
  final double diameter;

  /// The size of the icon.
  final double glyph;

  /// The width at [context], with the heights and the density of the theme
  /// there.
  double of(BuildContext context) {
    final t = FrostedTheme.of(context);
    final steps = t.controlHeights.atDensity(t.density);
    return FrostedInField.heightOf(context, switch (this) {
      regular => steps.medium,
      small => steps.small,
      large => steps.large,
    });
  }
}

/// A round button with an icon, on glass. With null as [onPressed] it is
/// disabled.
///
/// With [selected] it can be on, as for a favourite, and then has a dot below
/// its icon. The tap target is larger than the button, and a screen reader
/// reads [semanticLabel].
///
/// ```dart
/// FrostedIconButton(Icon(FrostedGlyphs.chevronLeft), semanticLabel: 'Back to Home', onPressed: () => Navigator.of(context).maybePop())
/// ```
class FrostedIconButton extends StatelessWidget {
  /// A button with an [icon].
  const FrostedIconButton(
    this.icon, {
    required this.semanticLabel,
    this.onPressed,
    this.selected,
    this.size = FrostedIconButtonSize.regular,
    this.badge = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// The icon.
  final Widget icon;

  /// Its name for a screen reader.
  final String semanticLabel;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether it is on; null for a button that can't be.
  final bool? selected;

  /// Its size.
  final FrostedIconButtonSize size;

  /// Whether it has the dot for something unread.
  final bool badge;

  /// Its style, over [FrostedComponentThemes.iconButton], also in the state
  /// `selected`.
  ///
  /// ```dart
  /// FrostedIconButton(
  ///   Icon(FrostedGlyphs.bell),
  ///   semanticLabel: 'Notifications',
  ///   onPressed: open,
  ///   style: const FrostedStyle(
  ///     shape: WidgetStatePropertyAll(
  ///       RoundedRectangleBorder(
  ///         borderRadius: BorderRadius.all(Radius.circular(12)),
  ///       ),
  ///     ),
  ///   ),
  /// )
  /// ```
  ///
  /// Doesn't use `iconColor`, `padding` and `textStyle`. Also uses
  /// `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final layers = FrostedStyleLayers(
      style,
      t.components.iconButton,
      const <WidgetState>{},
      t,
    );
    final d =
        (layers.sizeConstraints?.constrain(Size.square(size.of(context))) ??
                Size.square(size.of(context)))
            .shortestSide;
    final cut = layers.cut(FrostedCorners.full);
    return FrostedPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      // A toggle button: a button, selected while on, as Flutter's
      // `IconButton(isSelected:)` says it.
      selected: selected,
      radius: FrostedStyleLayers.radiusOf(cut, d, d / 2),
      shape: cut,
      builder: (context, states, _) => frostedIconButtonSurface(
        context,
        icon,
        states: states,
        enabled: onPressed != null,
        size: size,
        selected: selected,
        badge: badge,
        style: style,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(
        EnumProperty<FrostedIconButtonSize>(
          'size',
          size,
          defaultValue: FrostedIconButtonSize.regular,
        ),
      )
      ..add(FlagProperty('badge', value: badge, ifTrue: 'badge'))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// Draws an icon button in [states], for a component that handles the press
/// itself. A [diameter] replaces the width of [size], but not its icon. For
/// Frosted's own components.
///
/// The [style] uses only `backgroundColor`, `foregroundColor`, `sideColor`,
/// `overlayColor`, `side`, `shape`, `borderRadius`, `corners`, `minimumSize`,
/// `maximumSize`, `fixedSize`, `iconSize`, `depth` and `shadows`.
Widget frostedIconButtonSurface(
  BuildContext context,
  Widget icon, {
  required Set<WidgetState> states,
  required bool enabled,
  FrostedIconButtonSize size = FrostedIconButtonSize.regular,
  double? diameter,
  bool? selected,
  bool badge = false,
  FrostedStyle? style,
}) {
  final t = context.frostedTheme;
  final layers = FrostedStyleLayers(
    style,
    t.components.iconButton,
    const <WidgetState>{},
    t,
  );
  // The disc at the style's size, else the size's own (or the row's).
  final look = Size.square(diameter ?? size.of(context));
  final box = layers.sizeConstraints?.constrain(look) ?? look;
  final d = box.shortestSide;
  final s = layers.at(states);
  final on = selected ?? false;
  final cut = s.cut(FrostedCorners.full);
  final fill = s.fill;
  final side = s.side;
  final (edge, edges) = side == null
      ? (null, EdgeInsets.zero)
      : s.edgeOf(null, FrostedStrokes.regular);
  Widget disc = SizedBox.fromSize(
    size: box,
    // A disc of glass; on, it stays glass, a little clearer, with a dot
    // printed under its glyph, never a fill of ink.
    child: FrostedGlass(
      material: FrostedMaterial.pane,
      radius: BorderRadius.circular(d / 2),
      shape: cut,
      color: fill,
      overlayColor: s.overlay ?? (on ? t.glass.tint : null),
      edge: edge,
      edges: edges,
      sheen: t.glass.rim,
      // The disc is its box: its edge a ring inside it, never one
      // outside that stands it a pixel wider than the buttons beside it.
      ring: side == null ? (s.edge ?? t.glass.edge) : null,
      shadows: s.lift(const <BoxShadow>[]),
      child: Stack(
        alignment: Alignment.center,
        children: [
          _cutForDot(
            badge,
            Directionality.of(context) == TextDirection.rtl,
            d,
            s.iconSize ?? size.glyph,
            IconTheme.merge(
              data: IconThemeData(
                size: s.iconSize ?? size.glyph,
                color: s.foreground ?? t.colorScheme.textPrimary,
              ),
              child: icon,
            ),
          ),
          // On: a 5 dot in the glyph's ink, centred in the room under it.
          Positioned(
            bottom: ((d - (s.iconSize ?? size.glyph)) / 2 - 5) / 2,
            child: FrostedFade(
              opacity: on ? 1 : 0,
              child: SizedBox.square(
                dimension: 5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: s.foreground ?? t.colorScheme.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  disc = s.sized(disc);
  if (badge) {
    disc = Stack(
      clipBehavior: Clip.none,
      children: [
        disc,
        const PositionedDirectional(
          top: FrostedChromeMetrics.bellDotTop,
          end: FrostedChromeMetrics.bellDotRight,
          child: FrostedBadgeDot(),
        ),
      ],
    );
  }
  disc = FrostedDim(off: !enabled, child: disc);
  return disc;
}

/// The icon of a button, with a hole round the dot for something unread when it
/// has a [badge].
Widget _cutForDot(
  bool badge,
  bool rtl,
  double diameter,
  double glyph,
  Widget icon,
) {
  if (!badge) return icon;
  const r = FrostedChromeMetrics.bellDot / 2;
  final inset = (diameter - glyph) / 2;
  // The dot's centre in the glyph's box.
  final fromLeft = diameter - FrostedChromeMetrics.bellDotRight - r - inset;
  final centre = Offset(
    rtl ? glyph - fromLeft : fromLeft,
    FrostedChromeMetrics.bellDotTop + r - inset,
  );
  return FrostedCut(
    clipper: FrostedCutClipper(
      (_) => Path()
        ..addOval(
          Rect.fromCircle(
            center: centre,
            radius: r + FrostedChromeMetrics.bellDotRing,
          ),
        ),
      centre,
    ),
    child: icon,
  );
}

/// The dot for something unread.
///
/// ```dart
/// FrostedBadgeDot()
/// ```
class FrostedBadgeDot extends StatelessWidget {
  /// The dot for something unread.
  const FrostedBadgeDot({this.style, super.key});

  /// Its style, over [FrostedComponentThemes.mark], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.mark],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: FrostedChromeMetrics.bellDot,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: t.colorScheme.unreadDot,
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
  }
}

/// The space after [button] at the end of a field [field] high: `end` is the
/// same as above it. A round button is at the end of the area that can be
/// pressed, which has `air` before it. Null for a widget without a surface of
/// its own. Not exported.
({double end, double air})? frostedFieldEnd(
  BuildContext context,
  Widget? button,
  double field,
) {
  final own = switch (button) {
    FrostedIconButton(:final size) => size.of(context),
    _ => frostedButtonHeight(context, button),
  };
  if (own == null) return null;
  final face = math.min(own, field - 8);
  return (
    end: (field - face) / 2,
    air: button is FrostedIconButton
        ? math.max(0, FrostedBreakpoints.hitTargetOf(context) - face)
        : 0,
  );
}
