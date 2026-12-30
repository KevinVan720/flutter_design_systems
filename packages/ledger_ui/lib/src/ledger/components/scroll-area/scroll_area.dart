/// A scroll view with its own scroll bar.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../pressable/pressable.dart';
import '../../parts/corners.dart';
import '../../theme.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A part of a page that scrolls by itself, with a scroll bar and the arrow
/// keys.
///
/// Give [child] the same [controller].
///
/// ```dart
/// LedgerScrollArea(controller: scroll, semanticLabel: 'Terms', child: SingleChildScrollView(controller: scroll, child: const Text('Terms')))
/// ```
class LedgerScrollArea extends StatelessWidget {
  /// A scroll bar and keys for [child].
  const LedgerScrollArea({
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The scroll controller of [child].
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// Whether it scrolls down or sideways.
  final Axis axis;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [LedgerComponentThemes.scrollbar].
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `textStyle`, `iconSize`,
  /// `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ScrollController>('controller', controller))
      ..add(DiagnosticsProperty<Axis>('axis', axis))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final motion = LedgerMotion.of(context).baseDuration;
    return RawScrollArea(
      controller: controller,
      axis: axis,
      semanticLabel: semanticLabel,
      thumbBuilder: (context, thumb) {
        final hot =
            thumb.states.contains(WidgetState.hovered) ||
            thumb.states.contains(WidgetState.pressed);
        final so = LedgerStyleOf([style, t.components.scrollbar], thumb.states);
        // Its thickness: the style's size across the axis, else 3 (5 hot).
        final own = hot ? _hot : _rest;
        final box = so.sized(BoxConstraints.tight(Size.square(own)));
        final across = axis == Axis.vertical ? box.maxWidth : box.maxHeight;
        return AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: motion,
          child: Center(
            child: AnimatedContainer(
              duration: motion,
              width: axis == Axis.vertical ? across : null,
              height: axis == Axis.horizontal ? across : null,
              decoration: BoxDecoration(
                color:
                    so.backgroundColor ?? (hot ? t.textSecondary : t.textFaint),
                borderRadius: ledgerOwnRadius(
                  t,
                  so,
                  RawCorner.full,
                  BorderRadius.circular(across / 2),
                ),
                border: so.side == null
                    ? null
                    : Border.fromBorderSide(so.side!),
              ),
            ),
          ),
        );
      },
      frameBuilder: (context, states, area) {
        final focused = states.contains(WidgetState.focused);
        final so = LedgerStyleOf([style, t.components.scrollbar], states);
        final room = so.padding(Directionality.of(context));
        // The keyboard's focus: the double rule beneath the view, as under
        // every other part. No frame.
        return LedgerFocusRing(
          borderRadius: BorderRadius.zero,
          color: so.sideColor ?? t.textPrimary,
          shown: focused,
          child: room == null ? area : Padding(padding: room, child: area),
        );
      },
      // The rule above is the view's one bar: the app's scroll behaviour
      // draws none of its own over it.
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: child,
      ),
    );
  }

  static const double _rest = 3;
  static const double _hot = 5;
}
