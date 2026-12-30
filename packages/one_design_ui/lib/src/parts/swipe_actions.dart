import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// An action behind the row of a [OneSwipeActions].
///
/// {@category Containers}
typedef OneSwipeAction = RawSwipeAction;

/// Opens and closes a [OneSwipeActions] from outside.
///
/// {@category Containers}
typedef OneSwipeActionsController = RawSwipeActionsController;

/// A row that is swiped to show actions behind it. A screen reader and a
/// keyboard reach them without a swipe.
///
/// ```dart
/// OneSwipeActions(
///   endActions: [
///     OneSwipeAction(
///       label: 'Delete',
///       leading: const OneIcon(OneIcons.trash),
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   child: OneListTile(title: const Text('Budget review'), onTap: open),
/// )
/// ```
///
/// {@category Containers}
class OneSwipeActions extends StatelessWidget {
  /// The row [child] with [startActions] and [endActions] behind it.
  const OneSwipeActions({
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

  /// The actions at the start, from the edge of the row.
  final List<OneSwipeAction> startActions;

  /// The actions at the end, from the edge of the row.
  final List<OneSwipeAction> endActions;

  /// Whether a long swipe calls the outermost action.
  final bool fullSwipe;

  /// Opens and closes it from outside.
  final OneSwipeActionsController? controller;

  /// Called with whether it is open now.
  final ValueChanged<bool>? onOpenChanged;

  /// Its style, over [OneThemeData.swipeActionsStyle]: the background of the
  /// actions, their text and icons, and the corners.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final layers = [style, theme.swipeActionsStyle];
    final words = theme.textTheme.caption.copyWith(
      fontVariations: const [FontVariation.weight(600)],
    );
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      fullSwipe: fullSwipe,
      controller: controller,
      onOpenChanged: onOpenChanged,
      actionExtent: _extent(context, words),
      actionBuilder: (context, action, details) =>
          _action(OnePart(context, layers, details.states), action, details),
      child: child,
    );
  }

  Widget _action(
    OnePart part,
    OneSwipeAction action,
    RawSwipeActionDetails details,
  ) {
    final c = part.colors;
    final isRed = action.isDestructiveAction;
    final fill = isRed
        ? c.danger
        : details.armed
        ? part.accent
        : part.ground.fillColor(c);
    final ink = part.ink(
      isRed
          ? oneOn(c.danger)
          : details.armed
          ? part.onAccent
          : c.ink,
    );
    final style = part.text(
      part.theme.textTheme.caption.copyWith(
        fontVariations: const [FontVariation.weight(600)],
      ),
      ink,
    );
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(4, 2, 4 + details.underlap, 2),
      child: OnePressable(
        minSize: Size.zero,
        child: part.surface(
          OneFace(fill: fill, radius: 16, smooth: OneFace.running),
          child: LayoutBuilder(
            builder: (context, box) {
              // While the row is part way open the piece is narrower than its
              // words: they come once they fit.
              final room = box.maxWidth - 12;
              final open = details.reveal >= 1;
              final scaler = MediaQuery.textScalerOf(context);
              final icon = action.leading != null && room >= scaler.scale(22);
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
                          size: part.look.iconSize ?? 22,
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
