import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';

/// A section of a page, on a card. With [onTap] all of it can be pressed.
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
  /// A card around [child].
  const NothingCard({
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

  /// Its style, over [NothingThemeData.cardStyle]: the background, the outline,
  /// the corners, the space inside and the mouse cursor.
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
