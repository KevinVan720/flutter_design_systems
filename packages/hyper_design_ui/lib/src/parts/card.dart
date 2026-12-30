import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../theme/feel.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A section of a page, on a card. With [onTap] all of it can be pressed, and
/// [HyperFeel.give] says what it does then. On a page with a `HyperBackdrop` it
/// is of glass.
///
/// ```dart
/// HyperCard(
///   onTap: openWeek,
///   child: const Text('12 h 40 min this week'),
/// )
/// ```
///
/// {@category Containers}
class HyperCard extends StatelessWidget {
  /// A card around [child].
  const HyperCard({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  });

  /// What is on it.
  final Widget child;

  /// Called when it is pressed; null: it can't be pressed.
  final VoidCallback? onTap;

  /// The name for a screen reader, in place of what is on it.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [HyperThemeData.cardStyle]: the background, the outline,
  /// the corners, the space inside and the mouse cursor.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).cardStyle];
    final tap = onTap;
    if (tap == null) return _panel(HyperPart(context, layers, const {}));
    return RawButton(
      onPressed: tap,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: HyperPart.cursor(layers),
      builder: (context, states, _) =>
          HyperPressable(child: _panel(HyperPart(context, layers, states))),
    );
  }

  Widget _panel(HyperPart part) => HyperGround(
    kind: HyperGroundKind.card,
    child: part.surface(
      HyperFace(
        fill: part.ground.cardColor(part.colors),
        material: HyperMaterial.card,
      ),
      sink: 0.96,
      tilts: onTap != null,
      child: Padding(
        padding: part.padding(const EdgeInsets.all(16)),
        child: child,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
