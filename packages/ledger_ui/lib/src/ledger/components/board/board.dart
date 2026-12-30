/// A board of columns with cards.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/dashed.dart';
import '../../parts/face.dart';
import '../../parts/state_face.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// Columns with cards that can be dragged from one to another.
///
/// You hold the lists: change them in [onMove], or the card goes back. It needs
/// a height, so put it into an [Expanded] or a [SizedBox].
///
/// ```dart
/// SizedBox(height: 400, child: LedgerBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class LedgerBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const LedgerBoard({
    super.key,
    required this.columns,
    required this.labelOf,
    required this.itemBuilder,
    this.onMove,
    this.canMove,
    this.keyOf,
    this.onActivate,
    this.columnWidth = 272,
    this.padding = EdgeInsets.zero,
    this.controller,
    this.semanticLabel,
    this.style,
  });

  /// The columns.
  final List<RawBoardColumn<T>> columns;

  /// The name of a card for a screen reader.
  final String Function(T item) labelOf;

  /// Builds what is on a card.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Called when a card is put somewhere else; null: cards can't be moved.
  final ValueChanged<RawBoardMove<T>>? onMove;

  /// Whether a card may go to a place; null allows every place.
  final bool Function(RawBoardMove<T> move)? canMove;

  /// What tells one card from the others; null takes the item itself.
  final Object Function(T item)? keyOf;

  /// Called when a card is pressed; null does nothing.
  final ValueChanged<T>? onActivate;

  /// The width of a column. Columns that all fit share the width of the board.
  final double columnWidth;

  /// The space around the columns.
  final EdgeInsets padding;

  /// Scrolls the board sideways; null creates one.
  final ScrollController? controller;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [LedgerComponentThemes.board]. It is a card's; a card that
  /// is dragged has the state `dragged`.
  ///
  /// Doesn't use `minimumSize`, `maximumSize`, `fixedSize` and `iconSize`.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return RawBoard<T>(
      columns: columns,
      labelOf: labelOf,
      onMove: onMove,
      canMove: canMove,
      keyOf: keyOf,
      onActivate: onActivate,
      columnWidth: columnWidth,
      columnSpacing: LedgerSpacing.s20,
      itemSpacing: LedgerSpacing.s8,
      padding: padding,
      controller: controller,
      semanticLabel: semanticLabel,
      motion: LedgerMotion.of(context).base,
      // Room for a slip's shadow.
      itemsPadding: const EdgeInsets.only(
        top: LedgerSpacing.s12,
        bottom: LedgerSpacing.s16,
      ),
      slotBuilder: (context) => CustomPaint(
        painter: LedgerDashedOutline(
          radius: ledgerStep(t, RawCorner.small),
          color: t.accentRule,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.accentSubtle,
            borderRadius: ledgerStep(t, RawCorner.small),
          ),
          child: const SizedBox.expand(),
        ),
      ),
      columnBuilder: (context, column, cards) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Heading(details: column),
          Expanded(child: cards),
        ],
      ),
      itemBuilder: (context, item, details) =>
          _card(context, details, itemBuilder(context, item)),
    );
  }

  // A slip of paper under a fine rule: only a held one casts a shadow.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    Widget child,
  ) {
    final t = context.ledgerTheme;
    final states = details.states;
    final held = details.isDragged;
    final so = LedgerStyleOf([style, t.components.board], states);
    final direction = Directionality.of(context);
    return LedgerSurface(
      style: so.dress(
        LedgerSurfaceStyle(
          foregroundColor: t.textPrimary,
          decoration: RawBoxDecoration(
            color: t.surface,
            borderRadius: ledgerRadius(t, so, RawCorner.small),
            border: Border.all(color: held ? t.borderStrong : t.border),
            boxShadow: held ? t.dialogShadow : null,
          ),
        ),
      ),
      builder: (context, face, child) {
        final corners = (face.decoration.borderRadius ?? BorderRadius.zero)
            .resolve(direction);
        return LedgerStateSurface(
          states: held
              ? states.intersection(const {WidgetState.focused})
              : states,
          borderRadius: corners,
          child: DecoratedBox(
            decoration: face.decoration,
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding:
                    so.padding(direction) ??
                    const EdgeInsets.symmetric(
                      horizontal: LedgerSpacing.s12,
                      vertical: LedgerSpacing.s12,
                    ),
                child: IconTheme.merge(
                  data: IconThemeData(color: face.foregroundColor),
                  child: DefaultTextStyle.merge(
                    style: so.textStyleIn(t.bodySmall, face.foregroundColor),
                    child: child!,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('columns', [for (final c in columns) c.label]),
      )
      ..add(ObjectFlagProperty<String Function(T item)>.has('labelOf', labelOf))
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T item)>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawBoardMove<T>>>.has('onMove', onMove),
      )
      ..add(
        ObjectFlagProperty<bool Function(RawBoardMove<T> move)>.has(
          'canMove',
          canMove,
        ),
      )
      ..add(ObjectFlagProperty<Object Function(T item)>.has('keyOf', keyOf))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onActivate', onActivate))
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 272.0))
      ..add(
        DiagnosticsProperty<EdgeInsets>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }
}

// A column's name in the small capitals and its count in the mono over the dark
// rule, and the app's own at its end. The rule turns to the accent while a card
// is over the column.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final column = details.column;
    return LedgerSurface(
      style: LedgerSurfaceStyle(
        foregroundColor: t.textPrimary,
        rule: details.isTarget ? t.accent : t.headRule,
      ),
      builder: (context, face, child) => DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: face.rule!, width: 1.5)),
        ),
        child: child,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: t.density.height(44, least: 32)),
        child: Row(
          children: [
            Expanded(
              child: Row(
                spacing: LedgerSpacing.s8,
                children: [
                  Flexible(
                    child: Semantics(
                      header: true,
                      child:
                          column.labelWidget ??
                          Text(
                            upperCaseFor(
                              column.label,
                              Localizations.maybeLocaleOf(context),
                            ),
                            semanticsLabel: column.label,
                            style: t.label.colored(t.textPrimary),
                          ),
                    ),
                  ),
                  if (column.labelWidget == null)
                    Text(
                      RawWidgetsLocalizations.of(context)
                          .formatDecimal(details.count),
                      style: t.meta.colored(t.textSecondary),
                    ),
                ],
              ),
            ),
            ?column.trailing,
          ],
        ),
      ),
    );
  }
}
