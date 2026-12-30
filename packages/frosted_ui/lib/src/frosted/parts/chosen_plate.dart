import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'css_shadow.dart';
import 'face.dart';

/// The background of the selected item, as in tabs, the sidebar or a menu. It
/// is a lighter colour on the glass, without a border or a shadow. For
/// Frosted's own components.
class FrostedChosenPlate extends StatelessWidget {
  /// A background for a [child].
  const FrostedChosenPlate({
    required this.radius,
    this.shape,
    this.padding = EdgeInsets.zero,
    this.child,
    @Deprecated(
      'The plate is always paint over the bar glass. This has no effect.',
    )
    this.painted = false,
    super.key,
  });

  /// Has no effect.
  @Deprecated(
    'The plate is always paint over the bar glass. This has no effect.',
  )
  final bool painted;

  /// The corners.
  final BorderRadius radius;

  /// The shape from a style, instead of [radius].
  final OutlinedBorder? shape;

  /// The padding.
  final EdgeInsets padding;

  /// The selected item; null when the background slides below the items.
  final Widget? child;

  /// The colour of the background: nearly white in light mode, and a pale white
  /// in dark mode.
  static Color fillOf(FrostedThemeData t) =>
      t.isDark ? const Color(0x29FFFFFF) : t.glass.plane.withValues(alpha: .94);

  /// The colour of the text on it ([FrostedThemeData.onChosen]).
  static Color foregroundOf(FrostedThemeData t) => t.onChosen;

  /// The colour of its top edge, lighter than the rest.
  static Color lightOf(FrostedThemeData t) =>
      t.isDark ? const Color(0x52FFFFFF) : const Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    // Paint over the bar's glass, which already blurs what is behind it.
    return FrostedGlass(
      material: FrostedMaterial.paint,
      radius: radius,
      shape: shape,
      color: fillOf(t),
      padding: padding,
      child: child,
    );
  }

  /// The shadow of a selected chip, which has a surface of its own. The
  /// selected item of a bar has none.
  static List<BoxShadow> shadowsOf(FrostedThemeData t) => [
    frostedShadow(color: t.glass.edge, spread: FrostedStrokes.regular),
    if (t.isDark) ...t.shadows.raised,
    BoxShadow(
      color: t.isDark ? const Color(0x47000000) : const Color(0x0E2A2464),
      offset: const Offset(0, 4),
      blurRadius: t.isDark ? 12 : 16,
      spreadRadius: -4,
    ),
  ];

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('painted', value: painted, ifTrue: 'painted'))
      ..add(DiagnosticsProperty<BorderRadius>('radius', radius))
      ..add(DiagnosticsProperty<OutlinedBorder>('shape', shape))
      ..add(DiagnosticsProperty<EdgeInsets>('padding', padding));
  }
}
