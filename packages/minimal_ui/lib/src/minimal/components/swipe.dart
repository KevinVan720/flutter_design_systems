/// Rows with actions behind them, which a swipe shows.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../helpers/kit_paint.dart';
import '../component_themes.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'tag.dart';

/// An action behind a row, for [MinimalSwipeActions].
///
/// ```dart
/// MinimalSwipeAction('Archive', icon: Icon(LucideIcons.archive), onPressed: archive)
/// ```
@immutable
class MinimalSwipeAction {
  /// An action labelled [label].
  const MinimalSwipeAction(
    this.label, {
    required this.onPressed,
    this.icon,
    this.destructive = false,
    this.tone,
  });

  /// The label.
  final String label;

  /// Called when pressed; the row then closes.
  final VoidCallback onPressed;

  /// An icon above the label. A row that isn't tall enough leaves it out.
  final Widget? icon;

  /// Whether it deletes something: it is red, whatever [tone] says.
  final bool destructive;

  /// What it means, which gives it its colour; null, and [MinimalTone.primary],
  /// is the text colour.
  final MinimalTone? tone;

  /// The tone it has with [tone] and [destructive].
  MinimalTone get resolvedTone =>
      destructive ? MinimalTone.destructive : (tone ?? MinimalTone.primary);
}

/// A row with actions behind it, which a swipe to the side shows. The arrow
/// keys show them too, and a screen reader lists them for the row.
///
/// For a row that can only be deleted use a [MinimalDismissible].
///
/// ```dart
/// MinimalSwipeActions(trailing: [MinimalSwipeAction('Delete', destructive: true, icon: Icon(LucideIcons.trash2), onPressed: delete)], child: row)
/// ```
class MinimalSwipeActions extends StatelessWidget {
  /// [child] with actions behind it.
  const MinimalSwipeActions({
    super.key,
    required this.child,
    this.leading = const [],
    this.trailing = const [],
    this.allowsFullSwipe = false,
    this.initiallyOpen = false,
    this.style,
  });

  /// The row.
  final Widget child;

  /// The actions at the start of the row, the outermost first.
  final List<MinimalSwipeAction> leading;

  /// The actions at the end of the row, the outermost first.
  final List<MinimalSwipeAction> trailing;

  /// Whether a long swipe calls the first action right away.
  final bool allowsFullSwipe;

  /// Whether the actions show at first, as a hint that the row can be swiped.
  final bool initiallyOpen;

  /// The style of an action, over [MinimalComponentThemes.swipeActions]. `side`
  /// is the line beside it, and a size only sets its least width.
  ///
  /// Doesn't use `shape`, `borderRadius`, `corners`, `depth`, `shadows` and
  /// `tapTargetSize`. Also uses `iconColor`.
  final MinimalStyle? style;

  /// The least width of an action. A longer label makes all of them wider.
  static const double actionWidth = 64;

  /// The width of the actions: [actionWidth], or what the longest label needs.
  double _extent(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.swipeActions], const {});
    final type = so.text(_ActionCell.labelStyleOf(t), t.foreground);
    final air = so.paddingIn(context)?.horizontal ?? 2 * _ActionCell.padH;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    var extent = so.boxSize(const Size(actionWidth, 0)).width;
    for (final a in [...leading, ...trailing]) {
      final word = TextPainter(
        text: TextSpan(text: a.label, style: type),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      extent = math.max(extent, (word.width + air).ceilToDouble());
      word.dispose();
    }
    return extent;
  }

  static RawSwipeAction _design(MinimalSwipeAction a) => RawSwipeAction(
    label: a.label,
    onPressed: () {
      HapticFeedback.selectionClick();
      a.onPressed();
    },
    isDestructiveAction: a.destructive,
    data: a,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    // The row slides within its own box: what moves past the list's edge
    // is cut there, never hanging past the hairlines or over a neighbour.
    return ClipRect(
      child: RawSwipeActions(
        // The arrow, as over every Minimal control but a link.
        mouseCursor: SystemMouseCursors.basic,
        startActions: [for (final a in leading) _design(a)],
        endActions: [for (final a in trailing) _design(a)],
        actionExtent: _extent(context),
        fullSwipe: allowsFullSwipe,
        initiallyOpen: initiallyOpen,
        actionBuilder: (context, action, state) => _ActionCell(
          action: action.data! as MinimalSwipeAction,
          state: state,
          styles: [style, t.components.swipeActions],
        ),
        // The row's own ground, so the actions stay hidden under it until
        // it moves.
        child: ColoredBox(color: t.background, child: child),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalSwipeAction>('leading', leading))
      ..add(IterableProperty<MinimalSwipeAction>('trailing', trailing))
      ..add(
        FlagProperty(
          'allowsFullSwipe',
          value: allowsFullSwipe,
          ifTrue: 'allowsFullSwipe',
        ),
      )
      ..add(
        FlagProperty(
          'initiallyOpen',
          value: initiallyOpen,
          ifTrue: 'initiallyOpen',
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// An action: the icon above the label, or only the label in a low row.
class _ActionCell extends StatelessWidget {
  const _ActionCell({
    required this.action,
    required this.state,
    required this.styles,
  });

  final MinimalSwipeAction action;
  final RawSwipeActionDetails state;

  /// The styles; the first that sets a property counts.
  final List<MinimalStyle?> styles;

  /// The space above and below the content.
  static const double _padV = 3;
  static const double _gap = MinimalSpacing.s2;
  static const double _glyph = MinimalIconSize.i14;

  /// The space on each side of the label.
  static const double padH = MinimalSpacing.s12;

  /// The text style of the label in the theme [t].
  static TextStyle labelStyleOf(MinimalThemeData t) => t.caption.medium;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final states = state.states;
    final so = RawStyleOf(styles, states);
    // The accent is the page's one act, so a swipe's word never wears it.
    final ink =
        so.foregroundColor ??
        switch (action.resolvedTone) {
          MinimalTone.primary => t.foreground,
          MinimalTone.success => t.successText,
          MinimalTone.warning => t.warningText,
          MinimalTone.destructive => t.destructiveText,
          MinimalTone.neutral => t.mutedForeground,
        };
    final labelStyle = so.text(labelStyleOf(t), ink);
    final icon = action.icon;
    final glyph = so.iconSize ?? _glyph;
    final room =
        so.paddingIn(context) ??
        const EdgeInsets.symmetric(horizontal: padH, vertical: _padV);
    // The press wash and the focus ring lie inside the square: its
    // neighbours butt against it.
    return Container(
      foregroundDecoration: BoxDecoration(
        color:
            so.resolvedOverlayColor ??
            (states.down ? t.foreground.withValues(alpha: 0.08) : null),
        border: states.ring
            ? Border.fromBorderSide(
                minimalLineSide(
                  t.ring,
                  t.focusWidth,
                ).copyWith(strokeAlign: BorderSide.strokeAlignInside),
              )
            : null,
      ),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: so.backgroundColor ?? t.muted,
            // The strip runs from the row's edge inward (ui_core reverses
            // the end side), so the side toward the row is the end.
            border: BorderDirectional(end: so.rule(t.rule)),
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              final size = labelStyle.fontSize ?? 12;
              final line =
                  MediaQuery.textScalerOf(context).scale(size) *
                  (labelStyle.height ?? 1.2);
              final both =
                  icon != null &&
                  c.maxHeight >= room.vertical + glyph + _gap + line;
              return Center(
                child: Padding(
                  padding: room,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (both) ...[
                        minimalGlyph(
                          icon,
                          size: glyph,
                          color: so.iconColor ?? ink,
                        ),
                        const SizedBox.square(dimension: _gap),
                      ],
                      // The row widens its squares to the widest word; a
                      // word that still overruns (a rounding) shrinks to fit
                      // rather than losing its end: the word is the action.
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            action.label,
                            style: labelStyle,
                            maxLines: 1,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A row that is deleted with a swipe from its end. A short swipe shows a
/// button to press; a long one deletes the row right away.
///
/// In [onDismissed] remove it from your list, and offer to undo that with
/// `showMinimalSnackBar`.
///
/// ```dart
/// MinimalDismissible(key: ValueKey(habit.id), onDismissed: () => remove(habit), child: row)
/// ```
class MinimalDismissible extends StatelessWidget {
  /// [child] with a swipe that deletes it.
  const MinimalDismissible({
    required super.key,
    required this.onDismissed,
    required this.child,
    this.label,
    this.style,
  });

  /// Called when the row has slid away. Remove it from your list.
  final VoidCallback onDismissed;

  /// The row.
  final Widget child;

  /// The label behind the row; [MinimalLocalizations.delete] when null.
  final String? label;

  /// The style of what is behind the row, over
  /// [MinimalComponentThemes.dismissible]. A size only sets how far a short
  /// swipe opens it.
  ///
  /// Doesn't use `sideColor`, `side`, `shape`, `borderRadius`, `corners`,
  /// `depth`, `shadows` and `tapTargetSize`. Also uses `iconColor`.
  final MinimalStyle? style;

  /// The share of the row's width from which a swipe deletes it.
  static const double deleteFraction = 0.4;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final styles = [style, t.components.dismissible];
    final so = RawStyleOf(styles, const {});
    final words = label ?? MinimalLocalizations.of(context).delete;
    final type = so.text(t.control, so.foregroundColor ?? t.destructiveText);
    final glyph = so.iconSize ?? MinimalIconSize.i16;
    final direction = Directionality.of(context);
    final gutter =
        so.paddingIn(context) ?? MinimalInsets.gutter.resolve(direction);
    // The ground held open is as wide as its glyph and word in the gutters.
    final word = TextPainter(
      text: TextSpan(text: words, style: type),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final extent = so
        .boxSize(
          Size(
            (gutter.horizontal + glyph + MinimalSpacing.s8 + word.width)
                .ceilToDouble(),
            0,
          ),
        )
        .width;
    word.dispose();
    // The row leaves through its list's edge, not over what stands beyond.
    return ClipRect(
      child: RawSwipeActions(
        // The arrow, as over every Minimal control but a link.
        mouseCursor: SystemMouseCursors.basic,
        endActions: [
          RawSwipeAction(
            label: words,
            onPressed: onDismissed,
            isDestructiveAction: true,
          ),
        ],
        actionExtent: extent,
        fullSwipeFraction: deleteFraction,
        actionBuilder: (context, action, details) {
          final states = details.states;
          final ds = RawStyleOf(styles, states);
          // The press wash and the focus ring lie inside the ground, as a
          // swipe action's do.
          return Container(
            foregroundDecoration: BoxDecoration(
              color:
                  ds.resolvedOverlayColor ??
                  (states.down ? t.foreground.withValues(alpha: 0.08) : null),
              border: states.ring
                  ? Border.fromBorderSide(
                      minimalLineSide(
                        t.ring,
                        t.focusWidth,
                      ).copyWith(strokeAlign: BorderSide.strokeAlignInside),
                    )
                  : null,
            ),
            // The ground stands still as the row uncovers it, its word at
            // the trailing gutter: laid out at its whole width however
            // little of it shows yet. It reads in the page's direction:
            // ui_core lays an end side's actions out mirrored, to order
            // them from the row's edge.
            child: Directionality(
              textDirection: direction,
              child: ExcludeSemantics(
                child: ClipRect(
                  child: LayoutBuilder(
                    builder: (context, c) => OverflowBox(
                      alignment: AlignmentDirectional.centerEnd,
                      minWidth: math.max(c.maxWidth, extent),
                      maxWidth: math.max(c.maxWidth, extent),
                      child: ColoredBox(
                        color: ds.backgroundColor ?? t.muted,
                        child: Padding(
                          padding: gutter,
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                MinimalIcon(
                                  LucideIcons.trash2,
                                  size: glyph,
                                  color: ds.iconColor ?? t.destructiveText,
                                ),
                                const SizedBox.square(
                                  dimension: MinimalSpacing.s8,
                                ),
                                Flexible(
                                  child: Text(
                                    words,
                                    style: ds.text(
                                      t.control,
                                      ds.foregroundColor ?? t.destructiveText,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        // The row's own ground, so the word stays hidden under it until it
        // moves.
        child: ColoredBox(color: t.background, child: child),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onDismissed', onDismissed))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
