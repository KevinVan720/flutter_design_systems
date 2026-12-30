import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../theme/bands.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'kit.dart';

/// A card for content that belongs together.
///
/// ```dart
/// PolariscopeCard(child: Text('Today'))
/// ```
///
/// {@category Containers}
class PolariscopeCard extends StatelessWidget {
  /// A card with [child].
  const PolariscopeCard({
    super.key,
    required this.child,
    this._padding,
    this.bands,
    this.focused = false,
    this.style,
  });

  /// The content.
  final Widget child;

  /// The space between its edge and [child]; that of its style when null, or
  /// else 16.
  EdgeInsetsGeometry get padding => _padding ?? const EdgeInsets.all(16);

  final EdgeInsetsGeometry? _padding;

  /// The bands of colour in it; the theme's when null.
  final PolariscopeBands? bands;

  /// Whether it shows the keyboard focus, for a card inside a [RawButton] of
  /// your own.
  final bool focused;

  /// Its style, over [PolariscopeThemeData.cardStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and
  /// `padding`, and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).cardStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return plateFace(
      context,
      kind: PolariscopeCard,
      bands: bands,
      focused: focused,
      child: Padding(
        padding:
            _padding ??
            RawStyleOf([
              style,
              theme.cardStyle,
            ], const {}).padding(Directionality.of(context)) ??
            const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}
