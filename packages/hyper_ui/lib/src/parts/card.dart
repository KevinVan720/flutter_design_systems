import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../theme/feel.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A part of a page on a white card (in the dark look, a dark grey one; on a
/// page with a ground of its own, one of glass).
///
/// With [onTap] the whole card is pressed: it sinks a little and tilts toward
/// the finger, as [HyperFeel.give] says.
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
  /// A card round [child].
  const HyperCard({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  });

  /// What stands on it.
  final Widget child;

  /// Called on a press on the card; null for one that is not pressed.
  final VoidCallback? onTap;

  /// What a screen reader says in place of what is on it.
  final String? semanticLabel;

  /// Its focus when it is pressed; its own when null.
  final FocusNode? focusNode;

  /// Its states when it is pressed, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [HyperThemeData.cardStyle]: the levers, the face, the
  /// corner, the padding and the cursor.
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
