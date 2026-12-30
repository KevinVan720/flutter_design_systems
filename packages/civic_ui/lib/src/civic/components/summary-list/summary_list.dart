import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/option.dart';
import '../../parts/overhang.dart';
import '../../parts/paint.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';
import '../link/link.dart';

/// A row of a [CivicSummaryList].
@immutable
class CivicSummaryRow {
  /// A row with [label] and [value].
  const CivicSummaryRow({
    required this.label,
    required this.value,
    this.actionLabel,
    this.actionSemanticLabel,
    this.onActionPressed,
    this.actionUrl,
  });

  /// The label, such as "Date of birth".
  final String label;

  /// The value.
  final Widget value;

  /// The label of the link, such as "Change".
  final String? actionLabel;

  /// The name of the link for a screen reader, such as "Change your name";
  /// [actionLabel] and [label] when null.
  final String? actionSemanticLabel;

  /// Called when the link is pressed. Without this or [actionLabel] there is no
  /// link.
  final VoidCallback? onActionPressed;

  /// The address of the page to change it, for the browser and a screen reader.
  /// Without one, the link is a button.
  final Uri? actionUrl;
}

/// A list of labels with their values, such as to check the answers of a form
/// before it is sent. Each row can have a link to change it.
///
/// ```dart
/// CivicSummaryList(rows: [
///   CivicSummaryRow(
///     label: 'Name',
///     value: const Text('Amara Okafor'),
///     actionLabel: 'Change',
///     actionSemanticLabel: 'Change name',
///     onActionPressed: () => router.go('/apply/name'),
///     actionUrl: Uri.parse('/apply/name'),
///   ),
/// ])
/// ```
class CivicSummaryList extends StatelessWidget {
  /// A list of [rows].
  const CivicSummaryList({super.key, required this.rows, this.style});

  /// The rows, in order.
  final List<CivicSummaryRow> rows;

  /// Its style, over [CivicThemeData.summaryListStyle].
  ///
  /// Doesn't use `fill`, `iconSize` and `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.summaryListStyle], const {});
    final words = so.foregroundColor;
    final own = so.textStyle;
    final text = words == null && own == null
        ? context.civicText
        : context.civicText.copyWith(
            label: context.civicText.label.merge(own).copyWith(color: words),
            body: context.civicText.body.merge(own).copyWith(color: words),
          );
    // An action's words stand centred in a tap target taller than their
    // line, by [half] over and under them. That room comes out of the row's
    // own padding ([take]), so the target is laid out whole: every box
    // round it holds all of it, and a tap anywhere on it lands.
    final line =
        MediaQuery.textScalerOf(context).scale(text.body.fontSize ?? 19) *
        (text.body.height ?? 1.25);
    final floor = RawTapTargets.of(context).sizeOn().height;
    final half = ((floor - line - CivicMetrics.bar) / 2).clamp(0.0, floor);
    final pad =
        so.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(vertical: CivicSpacing.s12);
    final take = math.min(half, math.min(pad.top, pad.bottom));
    // In an app the answers stand on a card, white on the ground, hairlines
    // between them; on the site, and in a summary card, on rules.
    final card = CivicCardScope.cards(context);
    // On a card the hairlines run from the words' start to the card's end
    // edge, as a list group's do; the words keep the card's room at the end.
    final end = card ? CivicSpacing.s16 : 0.0;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final list = LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth - end >= 560;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, row) in rows.indexed)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: card && i == rows.length - 1
                      ? null
                      : Border(
                          bottom: BorderSide(
                            color:
                                so.sideColor ??
                                so.side?.color ??
                                (card ? t.hairline : t.rule),
                            width: so.side?.width ?? 1,
                          ),
                        ),
                ),
                child: Padding(
                  // Stacked, a row without an action has no target to make
                  // room for: its answer stands as far over its rule as its
                  // question under the rule above.
                  padding: pad.copyWith(
                    top: wide ? pad.top - take : pad.top,
                    bottom: wide || _acts(row) ? pad.bottom - take : pad.bottom,
                    left: pad.left + (ltr ? 0 : end),
                    right: pad.right + (ltr ? end : 0),
                  ),
                  child: _row(row, wide, text, half, take),
                ),
              ),
          ],
        );
      },
    );
    if (!card) return civicSized(so, list);
    return civicSized(
      so,
      ClipPath.shape(
        shape: civicShape(t, so, RawCorner.medium),
        child: ColoredBox(
          color: t.background,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: CivicSpacing.s16),
            child: CivicCardScope(child: list),
          ),
        ),
      ),
    );
  }

  Widget _row(
    CivicSummaryRow row,
    bool wide,
    CivicTextTheme text,
    double half,
    double take,
  ) {
    final key = Semantics(
      container: true,
      child: Text(row.label, style: text.label),
    );
    final value = Semantics(
      container: true,
      child: DefaultTextStyle(style: text.body, child: row.value),
    );
    final action = !_acts(row)
        ? null
        : CivicLink(
            onPressed: row.onActionPressed,
            url: row.actionUrl,
            semanticLabel:
                row.actionSemanticLabel ?? '${row.actionLabel} ${row.label}',
            child: Text(row.actionLabel!),
          );
    // What the row's padding could not give stands over the room round the
    // target (a style's padding thinner than the target's spare room).
    Widget reach(Widget action, {required double top}) =>
        top == 0 && half == take
        ? action
        : CivicOverhang(top: top, bottom: half - take, child: action);
    if (wide) {
      // The question, the answer and the action share their first line; the
      // question and the answer keep the room the action's target takes
      // over and under its words.
      return Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: CivicSpacing.s16,
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: take),
              child: key,
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: take),
              child: value,
            ),
          ),
          if (action != null)
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 80),
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                widthFactor: 1,
                // The focus flood stands the edge's width past a link's
                // words: inset by as much, it ends where the rules end.
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: CivicMetrics.edge,
                  ),
                  child: reach(action, top: half - take),
                ),
              ),
            ),
        ],
      );
    }
    // Stacked, the action's words stand right under the answer and the rule
    // as far under them as over the question: its target stands over the
    // answer above it (inside the row, so a tap there lands on it) and
    // takes the room under it from the row's padding.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: CivicSpacing.s4,
      children: [
        key,
        value,
        if (action != null) reach(action, top: half),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('rows', rows.length))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

// Whether [row] shows its action.
bool _acts(CivicSummaryRow row) =>
    row.onActionPressed != null && row.actionLabel != null;

/// A card with a title for a [CivicSummaryList], for a page with several of
/// them.
///
/// ```dart
/// CivicSummaryCard(
///   title: Text('Vehicle 1'),
///   actions: [CivicLink(onPressed: remove, child: const Text('Remove'))],
///   child: CivicSummaryList(rows: rows),
/// )
/// ```
class CivicSummaryCard extends StatelessWidget {
  /// A card with [title].
  const CivicSummaryCard({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.style,
  });

  /// The title.
  final Widget title;

  /// The content, usually a [CivicSummaryList].
  final Widget child;

  /// Links after the title.
  final List<Widget> actions;

  /// Its style, over [CivicThemeData.summaryListStyle].
  ///
  /// Uses only `fill`, `side`, `shape`, `borderRadius`, `corners` and
  /// `padding`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.summaryListStyle], const {});
    // A card: white on the page's ground, its corners rounded, no stroke
    // (an app's side strokes it).
    final shape = civicShape(t, so, RawCorner.medium);
    return _stroked(
      so.side,
      shape,
      ClipPath.shape(
        shape: shape,
        child: ColoredBox(
          color: t.background,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ColoredBox(
                color: so.backgroundColor ?? t.surface,
                child: Padding(
                  padding:
                      so.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: CivicSpacing.s16,
                        vertical: CivicSpacing.s12,
                      ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: CivicSpacing.s16,
                    runSpacing: CivicSpacing.s8,
                    children: [
                      Semantics(
                        header: true,
                        child: civicText(title, text.headingS),
                      ),
                      if (actions.isNotEmpty)
                        Wrap(spacing: CivicSpacing.s16, children: actions),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CivicSpacing.s16,
                ),
                // The card is the list's: it stands no second one.
                child: CivicCardScope(child: child),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // [card] with [side] stroked round its [shape]; as it is with none.
  static Widget _stroked(BorderSide? side, OutlinedBorder shape, Widget card) =>
      side == null
      ? card
      : DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(shape: shape.copyWith(side: side)),
          child: card,
        );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
