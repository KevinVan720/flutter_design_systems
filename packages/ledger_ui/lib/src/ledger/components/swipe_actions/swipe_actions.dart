import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/corners.dart';

/// What a [LedgerSwipeAction] does, which sets its colour.
enum LedgerSwipeTone {
  /// Dark, for an ordinary action.
  plain,

  /// Green, for one that finishes something, such as paying.
  accent,

  /// Red, for one that deletes something.
  destructive,
}

/// A button behind a row of [LedgerSwipeActions].
///
/// ```dart
/// LedgerSwipeAction('Delete', icon: Icon(LucideIcons.trash2), tone: LedgerSwipeTone.destructive, onPressed: delete)
/// ```
class LedgerSwipeAction {
  /// A button called [label].
  const LedgerSwipeAction(
    this.label, {
    required this.onPressed,
    this.icon,
    this.tone = LedgerSwipeTone.plain,
  });

  /// Its label.
  final String label;

  /// Called when pressed; the row closes by itself.
  final VoidCallback onPressed;

  /// The icon above the label.
  final Widget? icon;

  /// What it does, which sets its colour.
  final LedgerSwipeTone tone;
}

/// A row that shows buttons when it is swiped aside.
///
/// A screen reader offers the same actions on the row.
///
/// ```dart
/// LedgerSwipeActions(trailing: [LedgerSwipeAction('Delete', icon: Icon(LucideIcons.trash2), tone: LedgerSwipeTone.destructive, onPressed: delete)], child: row)
/// ```
class LedgerSwipeActions extends StatelessWidget {
  /// Puts buttons behind [child].
  const LedgerSwipeActions({
    required this.child,
    this.leading = const [],
    this.trailing = const [],
    this.initiallyOpen = false,
    this.style,
    super.key,
  });

  /// The row.
  final Widget child;

  /// The buttons at the start.
  final List<LedgerSwipeAction> leading;

  /// The buttons at the end.
  final List<LedgerSwipeAction> trailing;

  /// Whether the row begins open, to show that it can be swiped.
  final bool initiallyOpen;

  /// The least width of a button.
  static const double actionWidth = 76;

  static RawSwipeAction _design(LedgerSwipeAction a) => RawSwipeAction(
    label: a.label,
    onPressed: a.onPressed,
    isDestructiveAction: a.tone == LedgerSwipeTone.destructive,
    data: a,
  );

  /// Its style, over [LedgerComponentThemes.swipeActions].
  ///
  /// Doesn't use `sideColor` and `overlayColor`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerSwipeAction>('leading', leading))
      ..add(IterableProperty<LedgerSwipeAction>('trailing', trailing))
      ..add(
        FlagProperty(
          'initiallyOpen',
          value: initiallyOpen,
          ifTrue: 'initiallyOpen',
        ),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.swipeActions], const {});
    final words = so.textStyleOver(t.tag);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    var width = actionWidth;
    for (final action in [...leading, ...trailing]) {
      painter.text = TextSpan(
        text: upperCaseFor(action.label, Localizations.maybeLocaleOf(context)),
        style: words,
      );
      painter.layout();
      width = math.max(width, painter.width.ceilToDouble() + 12);
    }
    painter.dispose();
    // A width the style gives: fixedSize pins each act, minimumSize and
    // maximumSize bound it.
    width = so.sized(BoxConstraints(minWidth: width, maxWidth: width)).minWidth;
    final count = math.max(1, math.max(leading.length, trailing.length));
    // The row slides within its own edges: it never runs into the page's
    // gutter, as an open row is cut where the list ends. The cut is at its
    // sides only, so what a row draws under its face (a focused row's
    // double rule) still shows.
    return ClipRect(
      clipper: const _SidesClipper(),
      child: LayoutBuilder(
        builder: (context, box) => RawSwipeActions(
          startActions: [for (final a in leading) _design(a)],
          endActions: [for (final a in trailing) _design(a)],
          actionExtent: math.max(1.0, math.min(width, box.maxWidth / count)),
          // A ledger's row never runs an act on a long swipe: it resists past
          // its acts, and an act is taken by its press.
          fullSwipe: false,
          initiallyOpen: initiallyOpen,
          actionBuilder: (context, action, details) =>
              _Cell(action: action.data! as LedgerSwipeAction, style: style),
          child: child,
        ),
      ),
    );
  }
}

/// Clips to the width of the row.
class _SidesClipper extends CustomClipper<Rect> {
  const _SidesClipper();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -size.height, size.width, 2 * size.height);

  @override
  bool shouldReclip(_SidesClipper oldClipper) => false;
}

/// One button.
class _Cell extends StatelessWidget {
  const _Cell({required this.action, this.style});

  final LedgerSwipeAction action;

  // The acts' style, over `components.swipeActions`.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.swipeActions], const {});
    final (own, ownInk) = switch (action.tone) {
      LedgerSwipeTone.plain => (t.surfaceInverse, t.textInverse),
      LedgerSwipeTone.accent => (t.accent, t.onAccent),
      LedgerSwipeTone.destructive => (t.danger, t.onDanger),
    };
    final fill = so.backgroundColor ?? own, ink = so.foregroundColor ?? ownInk;
    final room = so.padding(Directionality.of(context));
    return DecoratedBox(
      decoration: RawBoxDecoration(
        color: fill,
        borderRadius: ledgerGivesCorners(so)
            ? ledgerRadius(t, so, RawCorner.none)
            : null,
        border: so.side == null ? null : Border.fromBorderSide(so.side!),
        boxShadow: so.lift(null),
      ),
      child: Padding(
        padding: room ?? EdgeInsets.zero,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: _gap,
            children: [
              if (action.icon != null)
                ledgerIcon(
                  context,
                  action.icon!,
                  size: so.iconSize ?? LedgerIconSize.i18,
                  color: ink,
                ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  upperCaseFor(
                    action.label,
                    Localizations.maybeLocaleOf(context),
                  ),
                  semanticsLabel: action.label,
                  maxLines: 1,
                  softWrap: false,
                  style: so.textStyleIn(t.tag, ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const double _gap = 4;
}
