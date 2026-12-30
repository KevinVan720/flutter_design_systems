import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// An action of a [SpectrumSwipeActions].
///
/// {@category Containers}
typedef SpectrumSwipeAction = RawSwipeAction;

/// Opens and closes a [SpectrumSwipeActions] from outside.
///
/// {@category Containers}
typedef SpectrumSwipeActionsController = RawSwipeActionsController;

/// A row that shows actions when it is swiped to the side.
///
/// A screen reader and the keyboard get the actions as a menu, but not
/// everybody finds them, so put them in another place too.
///
/// ```dart
/// SpectrumSwipeActions(
///   endActions: [
///     SpectrumSwipeAction(
///       label: 'Delete',
///       leading: const SpectrumIcon(SpectrumIcons.delete),
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   child: SpectrumListTile(title: const Text('Budget review'), onPressed: open),
/// )
/// ```
///
/// {@category Containers}
class SpectrumSwipeActions extends StatelessWidget {
  /// A row with actions.
  const SpectrumSwipeActions({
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

  /// The actions at the start of the row, with the outermost first.
  final List<SpectrumSwipeAction> startActions;

  /// The actions at the end of the row, with the outermost first.
  final List<SpectrumSwipeAction> endActions;

  /// Whether a long swipe runs the outermost action.
  final bool fullSwipe;

  /// Opens and closes it from outside; null creates one.
  final SpectrumSwipeActionsController? controller;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// The style of the actions, over [SpectrumThemeData.swipeActionsStyle].
  ///
  /// Doesn't use `padding`, `minimumSize` and `mouseCursor`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SpectrumTheme.of(context);
    final layers = [style, theme.swipeActionsStyle];
    final words = theme.textTheme.ui.xs.copyWith();
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      fullSwipe: fullSwipe,
      controller: controller,
      onOpenChanged: onOpenChanged,
      actionExtent: _extent(context, words),
      actionBuilder: (context, action, details) => _action(
        SpectrumPart(context, layers, details.states),
        action,
        details,
      ),
      child: child,
    );
  }

  Widget _action(
    SpectrumPart part,
    SpectrumSwipeAction action,
    RawSwipeActionDetails details,
  ) {
    final c = part.colors;
    final isRed = action.isDestructiveAction;
    final ink = part.ink(
      isRed
          ? const Color(0xFFFFFFFF)
          : details.armed
          ? c.gray[25]
          : c.body,
    );
    final style = part.text(part.type.ui.xs.copyWith(), ink);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(3, 2, 3 + details.underlap, 2),
      child: SpectrumPressable(
        minSize: Size.zero,
        child: part.surface(
          SpectrumFace(
            fill: isRed
                ? part.isActive
                      ? c.strongFill(c.negative).$2
                      : c.fill(c.negative)
                : details.armed
                ? c.body
                : c.gray[part.isActive ? 200 : 100],
            radius: part.corners.control,
          ),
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
                    if (icon && label) const SizedBox(height: 3),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
