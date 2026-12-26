import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A part of a page on a white card (in the dark look, a dark grey one).
///
/// With [onTap] the whole card is pressed.
///
/// ```dart
/// OneCard(
///   onTap: openWeek,
///   child: const Text('12 h 40 min this week'),
/// )
/// ```
///
/// {@category Containers}
class OneCard extends StatelessWidget {
  /// A card round [child].
  const OneCard({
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

  /// Its look over [OneThemeData.cardStyle]: the levers, the face, the
  /// corner, the padding and the cursor.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).cardStyle];
    final tap = onTap;
    if (tap == null) return _panel(OnePart(context, layers, const {}));
    return RawButton(
      onPressed: tap,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: OnePart.cursor(layers),
      builder: (context, states, _) =>
          OnePressable(child: _panel(OnePart(context, layers, states))),
    );
  }

  Widget _panel(OnePart part) => OneGround(
    kind: OneGroundKind.card,
    child: part.surface(
      OneFace(
        fill: part.ground.cardColor(part.colors),
        smooth: OneFace.running,
      ),
      child: Padding(
        padding: part.padding(
          const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
        ),
        child: child,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
