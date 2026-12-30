import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../knobs.dart' show civicSpringOf;
import '../../parts/glyph_slot.dart';
import '../../parts/paint.dart';
import '../../parts/row_hover.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';
import '../icon-button/icon_button.dart';
import '../menu/menu.dart';

// A row's caller may open and shut it from outside.
export 'package:ui_core/ui_core.dart' show RawSwipeActionsController;

/// An action of a [CivicSwipeActions].
@immutable
class CivicSwipeAction {
  /// An action with [label].
  const CivicSwipeAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// The label, such as "Archive".
  final String label;

  /// Called when pressed.
  final VoidCallback onPressed;

  /// An icon above the label.
  final Widget? icon;

  /// Whether the action is destructive, such as deleting. It is then red.
  final bool isDestructiveAction;
}

/// A list row with actions that appear when it is swiped to the side.
///
/// Not everybody finds them, so a "More actions" button at the end of the row
/// opens a menu with the same actions; see [inSight].
///
/// ```dart
/// CivicSwipeActions(
///   menuLabel: 'Actions for Resident permit',
///   endActions: [
///     CivicSwipeAction(label: 'Archive', onPressed: () {}),
///     CivicSwipeAction(
///       label: 'Withdraw',
///       onPressed: () {},
///       isDestructiveAction: true,
///     ),
///   ],
///   child: CivicListRow(title: Text('Resident permit')),
/// )
/// ```
class CivicSwipeActions extends StatelessWidget {
  /// A row with actions behind [child].
  const CivicSwipeActions({
    super.key,
    required this.child,
    required this.menuLabel,
    this.startActions = const [],
    this.endActions = const [],
    this.inSight = true,
    this.fullSwipe = false,
    this.initiallyOpen = false,
    this.onOpenChanged,
    this.controller,
    this.style,
  });

  /// The row.
  final Widget child;

  /// The name of the menu button for a screen reader and its tooltip, such as
  /// "Actions for Resident permit".
  final String menuLabel;

  /// The actions at the start, the first one at the edge.
  final List<CivicSwipeAction> startActions;

  /// The actions at the end, the first one at the edge.
  final List<CivicSwipeAction> endActions;

  /// Whether the row has the button with the menu. Set it to false only when
  /// the actions are in another place on the page too.
  final bool inSight;

  /// Whether a swipe over most of the row runs the action at the edge.
  final bool fullSwipe;

  /// Whether the actions are visible at first, to show that the row can be
  /// swiped.
  final bool initiallyOpen;

  /// Called with true when the actions appear and false when they are hidden.
  final ValueChanged<bool>? onOpenChanged;

  /// Opens and closes the row from outside; null creates one.
  final RawSwipeActionsController? controller;

  /// The style of the actions, over [CivicThemeData.swipeActionsStyle]. `fill`
  /// and `foreground` don't change a destructive action, nor the second one of
  /// a side.
  ///
  /// Doesn't use `edge`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `shadows`.
  final CivicStyle? style;

  RawSwipeAction _design(CivicSwipeAction a) => RawSwipeAction(
    label: a.label,
    onPressed: a.onPressed,
    isDestructiveAction: a.isDestructiveAction,
    data: a,
  );

  @override
  Widget build(BuildContext context) {
    final all = [...endActions, ...startActions];
    final swiped = RawSwipeActions(
      motion: RawMotion.spring(
        dampingRatio: civicSpringOf(context.civicTheme.motion.panel)
            .dampingRatio,
        stiffness: civicSpringOf(context.civicTheme.motion.panel).stiffness,
      ),
      startActions: [for (final a in startActions) _design(a)],
      endActions: [for (final a in endActions) _design(a)],
      actionExtent: 88,
      fullSwipe: fullSwipe,
      initiallyOpen: initiallyOpen,
      onOpenChanged: onOpenChanged,
      controller: controller,
      actionBuilder: (context, action, details) => _Ground(
        action: action.data! as CivicSwipeAction,
        details: details,
        style: style,
      ),
      child: child,
    );
    if (!inSight || all.isEmpty) return swiped;
    // The menu's button beside the row, not in it: the row's words and its
    // swipe actions are one node to a screen reader, the button another.
    return _OneRow(
      row: swiped,
      end: CivicMenu<CivicSwipeAction>(
        semanticLabel: menuLabel,
        align: RawPopoverAlign.end,
        items: [
          for (final a in all)
            CivicMenuItem(
              value: a,
              label: a.label,
              icon: a.icon,
              isDestructiveAction: a.isDestructiveAction,
            ),
        ],
        onSelected: (a) => a.onPressed(),
        builder: (context, anchor) => CivicIconButton(
          icon: const CivicGlyph(RawGlyph.more),
          semanticLabel: menuLabel,
          tooltip: menuLabel,
          onPressed: anchor.toggle,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>(
          'startActions',
          startActions.map((a) => a.label),
        ),
      )
      ..add(
        IterableProperty<String>('endActions', endActions.map((a) => a.label)),
      )
      ..add(FlagProperty('inSight', value: inSight, ifFalse: 'not in sight'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// The row and its button, which change their colour together.
class _OneRow extends StatefulWidget {
  const _OneRow({required this.row, required this.end});

  final Widget row;
  final Widget end;

  @override
  State<_OneRow> createState() => _OneRowState();
}

class _OneRowState extends State<_OneRow> {
  bool _hovered = false;

  void _hover(bool hovered) {
    if (hovered != _hovered) setState(() => _hovered = hovered);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return MouseRegion(
      onEnter: (_) => _hover(true),
      onExit: (_) => _hover(false),
      // The row's grey across the whole row, the button's column too, on
      // the row's spring; the row inside leaves its own pointer's grey to it.
      child: CivicSpringValue(
        value: _hovered ? 0.5 : 0,
        role: CivicMotionRole.press,
        effects: true,
        builder: (context, touch, child) => ColoredBox(
          color: Color.lerp(
            t.surface.withValues(alpha: 0),
            Color.lerp(t.surface, civicRowWash(t), 0.6)!,
            touch.clamp(0.0, 1.0),
          )!,
          child: child,
        ),
        child: CivicRowHover(
          child: Row(
            children: [
              Expanded(child: widget.row),
              widget.end,
            ],
          ),
        ),
      ),
    );
  }
}

class _Ground extends StatelessWidget {
  const _Ground({
    required this.action,
    required this.details,
    required this.style,
  });

  final CivicSwipeAction action;
  final RawSwipeActionDetails details;
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final states = details.states;
    final so = RawStyleOf([style, t.swipeActionsStyle], states);
    final danger = action.isDestructiveAction;
    // The edge action on the action colour, the next on slate, one that
    // destroys something on red.
    final (Color ground, Color words) = danger
        ? (t.danger, t.onDanger)
        : details.index.isEven
        ? (so.backgroundColor ?? t.action, so.foregroundColor ?? t.onAction)
        : (t.textSecondary, t.background);
    final wash = states.contains(WidgetState.pressed)
        ? 1.0
        : states.contains(WidgetState.hovered) || details.armed
        ? 0.5
        : 0.0;
    final icon = action.icon;
    return CivicSpringValue(
      value: wash,
      role: CivicMotionRole.press,
      builder: (context, w, _) => CivicSpringValue(
        value: states.contains(WidgetState.focused) ? 1 : 0,
        role: CivicMotionRole.focus,
        effects: true,
        builder: (context, focus, _) {
          final face = Color.lerp(
            Color.lerp(ground, t.textPrimary, 0.3 * w)!,
            t.focus,
            focus,
          )!;
          final ink = Color.lerp(words, t.onFocus, focus)!;
          final outline = civicGivenOutline(t, so);
          return DecoratedBox(
            decoration: outline != null
                ? ShapeDecoration(color: face, shape: outline)
                : BoxDecoration(
                    color: face,
                    // The focus's thick dark bar along the foot.
                    border: Border(
                      bottom: BorderSide(
                        color: t.focusBar.withValues(alpha: focus),
                        width: CivicMetrics.bar,
                      ),
                    ),
                  ),
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: details.underlap),
              child: Center(
                child: Padding(
                  padding:
                      so.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(horizontal: CivicSpacing.s8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: CivicSpacing.s4,
                      children: [
                        if (icon != null)
                          CivicGlyphSlot(
                            icon,
                            size: so.iconSize ?? 24,
                            color: ink,
                            applyTextScaling: true,
                          ),
                        Text(
                          action.label,
                          maxLines: 1,
                          style: text.label
                              .merge(so.textStyle)
                              .copyWith(color: ink),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
