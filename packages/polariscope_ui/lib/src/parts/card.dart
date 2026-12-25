import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/moulding.dart';
import '../material/surface.dart';
import '../theme/bands.dart';
import '../theme/theme.dart';
import '../theme/style.dart';

/// A plate of clear plastic: a card, a panel. Parts resting on it share its
/// stress, so a press on the plate runs on under them.
///
/// ```dart
/// PolariscopeCard(child: Text('Today'))
/// ```
///
/// {@category Containers}
class PolariscopeCard extends StatelessWidget {
  /// A plate holding [child], [padding] inside its edge.
  const PolariscopeCard({
    super.key,
    required this.child,
    this._padding,
    this.bands,
    this.style,
  });

  /// The content.
  final Widget child;

  /// The space between the plate's edge and [child]; its style's, else 16,
  /// when null.
  EdgeInsetsGeometry get padding => _padding ?? const EdgeInsets.all(16);

  final EdgeInsetsGeometry? _padding;

  /// The colour this plate holds at rest, or null for the theme's.
  final PolariscopeBands? bands;

  /// Its style over [PolariscopeThemeData.cardStyle]: `backgroundColor` (its
  /// plate), `foregroundColor` and `textStyle` (its words), `borderRadius`,
  /// `padding`, and its own light ([PolariscopeBands.asStyle],
  /// [PolariscopeEffects.asStyle]).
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
    final c = theme.colors;
    return Moulding(
      kind: PolariscopeCard,
      mould: Mould(
        ground: c.plate,
        radius: theme.shapes.plate,
        plate: true,
        bands: bands,
      ),
      child: Padding(
        padding:
            _padding ??
            RawStyleOf([
              style,
              theme.cardStyle,
            ], const {}).padding(Directionality.of(context)) ??
            const EdgeInsets.all(16),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: c.ink),
          child: AppContent(child: child),
        ),
      ),
    );
  }
}
