import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A section of a page, on a card. With [onTap] all of it can be pressed.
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
  /// A card around [child].
  const OneCard({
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

  /// Its style, over [OneThemeData.cardStyle]: the background, the outline, the
  /// corners, the space inside and the mouse cursor.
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
      oneCardFace(part),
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
