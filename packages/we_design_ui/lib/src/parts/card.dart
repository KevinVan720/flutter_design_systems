import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';
import 'list_group.dart' show weEdges;
import 'page.dart' show weIsPhone;

/// A section of a page on white.
///
/// On a phone it goes from edge to edge of the page; in a wider window, or with
/// [inset], it is a block with round corners. With [onTap] the whole of it is
/// pressed, and grey while it is held.
///
/// ```dart
/// WeCard(
///   onTap: openWeek,
///   child: WeekSummary(week),
/// )
/// ```
///
/// {@category Containers}
class WeCard extends StatelessWidget {
  /// A card round [child].
  const WeCard({
    super.key,
    required this.child,
    this.onTap,
    this.inset,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  });

  /// What stands on it.
  final Widget child;

  /// Called on a press on the card; null for one that is not pressed.
  final VoidCallback? onTap;

  /// Whether it is a block with round corners rather than white from edge to
  /// edge; when null, by the window's width.
  final bool? inset;

  /// What a screen reader says in place of what is on it.
  final String? semanticLabel;

  /// Its focus when it is pressed; its own when null.
  final FocusNode? focusNode;

  /// Its states when it is pressed, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [WeThemeData.cardStyle]: the ground, the lines, the
  /// corner, the padding and the cursor.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).cardStyle];
    final tap = onTap;
    if (tap == null) return _card(context, WePart(context, layers, const {}));
    return RawButton(
      onPressed: tap,
      semanticLabel: semanticLabel,
      // A control on the card is reached apart from it.
      mergeSemantics: false,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: WePart.cursor(layers),
      builder: (context, states, _) =>
          _card(context, WePart(context, layers, states)),
    );
  }

  Widget _card(BuildContext context, WePart part) {
    final c = part.colors;
    // On a card or a sheet it is a grey block.
    final nested = WeGround.isCard(context);
    final block = nested || (inset ?? !weIsPhone(context));
    final body = Padding(
      padding: part.padding(const EdgeInsets.all(weSide)),
      child: WeGround.card(child: child),
    );
    return part.surface(
      WeFace(
        fill: nested ? c.fill : c.card,
        veil: part.veil,
        radius: block ? part.corners.card : 0,
        focusGap: block ? 2 : -4,
      ),
      child: block ? body : weEdges(part, body),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(DiagnosticsProperty<bool>('inset', inset, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
