import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// An action of a [WeSwipeActions].
///
/// {@category Containers}
typedef WeSwipeAction = RawSwipeAction;

/// Opens and closes a [WeSwipeActions] from your code.
///
/// {@category Containers}
typedef WeSwipeActionsController = RawSwipeActionsController;

/// A row that shows actions when it is swiped to the side.
///
/// A screen reader and the keyboard get the actions as a menu, but not
/// everybody finds them, so put them in another place too.
///
/// ```dart
/// WeSwipeActions(
///   endActions: [
///     WeSwipeAction(
///       label: 'Delete',
///       leading: const WeIcon(WeIcons.delete),
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   child: WeListTile(title: const Text('Budget review'), onTap: open),
/// )
/// ```
///
/// {@category Containers}
class WeSwipeActions extends StatelessWidget {
  /// A row with actions.
  const WeSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.fullSwipe = false,
    this.controller,
    this.onOpenChanged,
    this.style,
  });

  /// The row.
  final Widget child;

  /// The actions at the start of the row, with the outermost first.
  final List<WeSwipeAction> startActions;

  /// The actions at the end of the row, with the outermost first.
  final List<WeSwipeAction> endActions;

  /// Whether a long swipe runs the outermost action.
  final bool fullSwipe;

  /// Opens and closes it from your code; null creates one.
  final WeSwipeActionsController? controller;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// The style of the actions, over [WeThemeData.swipeActionsStyle].
  /// `backgroundColor` replaces the red of a destructive action too.
  ///
  /// Doesn't use `padding`, `minimumSize` and `mouseCursor`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final layers = [style, theme.swipeActionsStyle];
    final words = theme.textTheme.body.copyWith(height: 1.2);
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      fullSwipe: fullSwipe,
      controller: controller,
      onOpenChanged: onOpenChanged,
      actionExtent: _extent(context, words),
      actionBuilder: (context, action, details) =>
          _action(WePart(context, layers, details.states), action, details),
      child: child,
    );
  }

  Widget _action(
    WePart part,
    WeSwipeAction action,
    RawSwipeActionDetails details,
  ) {
    final c = part.colors;
    const white = Color(0xFFFFFFFF);
    final ink = part.ink(white);
    final style = part.text(part.type.body.copyWith(height: 1.2), ink);
    return Padding(
      padding: EdgeInsetsDirectional.only(end: details.underlap),
      child: WePressable(
        minSize: Size.zero,
        child: part.surface(
          WeFace(
            fill: action.isDestructiveAction
                ? c.danger
                : c.isDark
                ? const Color(0xFF4C4C4C)
                : const Color(0xFFC7C7CC),
            veil: details.armed ? c.mask : part.mask,
            radius: 0,
            focusGap: -4,
          ),
          child: LayoutBuilder(
            builder: (context, box) {
              // While the row is part way open the block is narrower than its
              // words: they come once they fit.
              final room = box.maxWidth - 16;
              final open = details.reveal >= 1;
              final scaler = MediaQuery.textScalerOf(context);
              final icon = action.leading != null && room >= scaler.scale(24);
              final label =
                  open ||
                  action.labelWidget == null &&
                      _width(context, action.label, style) <= room;
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 2,
                  children: [
                    if (icon)
                      IconTheme.merge(
                        data: IconThemeData(
                          color: part.iconInk(ink),
                          size: part.look.iconSize ?? 24,
                        ),
                        child: action.leading!,
                      ),
                    if (label)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: DefaultTextStyle(
                          style: action.leading == null
                              ? style
                              : style.copyWith(
                                  fontSize: part.type.caption.fontSize,
                                ),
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
    return (widest + 2 * weSide).clamp(64.0, math.max(64.0, most));
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('startActions', startActions.length, defaultValue: 0))
      ..add(IntProperty('endActions', endActions.length, defaultValue: 0))
      ..add(FlagProperty('fullSwipe', value: fullSwipe, ifTrue: 'full swipe'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
