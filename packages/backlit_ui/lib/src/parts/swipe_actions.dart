import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/lamps.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show backlitChosenLamp;
import 'common.dart';

/// One action behind a [BacklitSwipeActions]' row.
///
/// {@category Containers}
typedef BacklitSwipeAction = RawSwipeAction;

/// Opens and closes a [BacklitSwipeActions] from outside.
///
/// {@category Containers}
typedef BacklitSwipeActionsController = RawSwipeActionsController;

/// A row that slides aside from the actions behind it. The one a long swipe
/// is about to run has a lamp behind it.
///
/// A screen reader and the keyboard reach the actions from the row's own menu
/// of actions, without a swipe.
///
/// ```dart
/// BacklitSwipeActions(
///   endActions: [
///     BacklitSwipeAction(
///       label: 'Delete',
///       leading: const BacklitIcon(BacklitIcons.trash),
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   child: BacklitListTile(title: const Text('Budget review'), onTap: open),
/// )
/// ```
///
/// {@category Containers}
class BacklitSwipeActions extends StatelessWidget {
  /// [child] with [startActions] and [endActions] behind it.
  const BacklitSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.fullSwipe = true,
    this.controller,
    this.onOpenChanged,
    this.style,
  });

  /// The row.
  final Widget child;

  /// The actions a swipe towards the reading end shows, from the row's edge.
  final List<BacklitSwipeAction> startActions;

  /// The actions a swipe towards the reading start shows, from the row's
  /// edge.
  final List<BacklitSwipeAction> endActions;

  /// Whether a long swipe runs the outermost action.
  final bool fullSwipe;

  /// Opens and closes it from outside.
  final BacklitSwipeActionsController? controller;

  /// Called when it opens or closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Its look over [BacklitThemeData.swipeActionsStyle]: the actions' face and
  /// light, their words and icons, and the corner.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BacklitTheme.of(context);
    final layers = [style, theme.swipeActionsStyle];
    final words = theme.textTheme.caption.copyWith(
      fontVariations: const [FontVariation.weight(500)],
    );
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      fullSwipe: fullSwipe,
      controller: controller,
      onOpenChanged: onOpenChanged,
      actionExtent: _extent(context, words),
      actionBuilder: (context, action, details) => _action(
        BacklitPart(context, layers, details.states),
        action,
        details,
      ),
      child: child,
    );
  }

  Widget _action(
    BacklitPart part,
    BacklitSwipeAction action,
    RawSwipeActionDetails details,
  ) {
    final c = part.colors;
    final isRed = action.isDestructiveAction;
    final ink = part.ink(isRed ? c.danger : c.ink);
    final style = part.text(
      part.theme.textTheme.caption.copyWith(
        fontVariations: const [FontVariation.weight(500)],
      ),
      ink,
    );
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(3, 2, 3 + details.underlap, 2),
      child: BacklitPressable(
        minSize: Size.zero,
        child: part.surface(
          BacklitFace(
            fill: part.raised,
            radius: 18,
            gap: 7,
            touch: 0.7,
            lamps: isRed ? BacklitLamps.danger : null,
            lamp: details.armed && !part.isPlain ? backlitChosenLamp : null,
            edge: isRed && (details.armed || part.isPressed)
                ? c.danger
                : details.armed && part.isPlain
                ? c.ink
                : null,
          ),
          child: LayoutBuilder(
            builder: (context, box) {
              // While the row is part way open the piece is narrower than its
              // words: they come once they fit.
              final room = box.maxWidth - 12;
              final open = details.reveal >= 1;
              final scaler = MediaQuery.textScalerOf(context);
              final icon = action.leading != null && room >= scaler.scale(18);
              final label =
                  open ||
                  action.labelWidget == null &&
                      _width(context, action.label, style) <= room;
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon)
                      IconTheme.merge(
                        data: IconThemeData(
                          color: part.iconInk(ink),
                          size: part.look.iconSize ?? 18,
                        ),
                        child: action.leading!,
                      ),
                    if (icon && label) const SizedBox(height: 4),
                    if (label)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: DefaultTextStyle(
                          style: style,
                          textAlign: TextAlign.center,
                          child: action.labelWidget ?? Text(action.label),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  static double _width(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  // As wide as the widest action's words, within bounds.
  double _extent(BuildContext context, TextStyle style) {
    var widest = 0.0;
    for (final action in [...startActions, ...endActions]) {
      if (action.labelWidget == null) {
        widest = math.max(widest, _width(context, action.label, style));
      }
    }
    final most = MediaQuery.textScalerOf(context).scale(130);
    return (widest + 28).clamp(76.0, math.max(76.0, most));
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('startActions', startActions.length, defaultValue: 0))
      ..add(IntProperty('endActions', endActions.length, defaultValue: 0))
      ..add(
        FlagProperty('fullSwipe', value: fullSwipe, ifFalse: 'no full swipe'),
      )
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
