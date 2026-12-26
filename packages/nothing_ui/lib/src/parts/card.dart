import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';

/// A section of a page on a card.
///
/// With [onTap] the whole card is pressed: it shrinks a little under a finger.
///
/// ```dart
/// NothingCard(
///   onTap: openWeek,
///   child: WeekSummary(week),
/// )
/// ```
///
/// {@category Containers}
class NothingCard extends StatelessWidget {
  /// A card round [child].
  const NothingCard({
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

  /// Its look over [NothingThemeData.cardStyle]: the card, its edge, the
  /// corner, the padding and the cursor.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).cardStyle];
    final tap = onTap;
    if (tap == null) return _card(NothingPart(context, layers, const {}));
    return RawButton(
      onPressed: tap,
      semanticLabel: semanticLabel,
      // A control on the card is reached apart from it.
      mergeSemantics: false,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: NothingPart.cursor(layers),
      builder: (context, states, _) =>
          _card(NothingPart(context, layers, states)),
    );
  }

  Widget _card(NothingPart part) => part.surface(
    NothingFace(fill: part.over(part.colors.card), radius: part.corners.card),
    shrink: 0.96,
    child: Padding(
      padding: part.padding(const EdgeInsets.all(16)),
      child: NothingGround.card(child: child),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
