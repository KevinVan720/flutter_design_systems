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

/// A section of a page on a white background.
///
/// On a phone it is as wide as the page; in a wider window, or with [inset], it
/// has space around it and round corners.
///
/// With [onTap] it can be pressed.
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
  /// A card with [child].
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

  /// The content.
  final Widget child;

  /// Called when the card is pressed; null for one that can't be.
  final VoidCallback? onTap;

  /// Whether it has space around it and round corners. When null, it has them
  /// in a wide window.
  final bool? inset;

  /// The name for a screen reader, instead of the content.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [WeThemeData.cardStyle].
  ///
  /// Uses only `backgroundColor`, the border, `borderRadius`, `shadows`,
  /// `padding` and `mouseCursor`.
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
