/// A number with a label, and several of them in a row.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../helpers/styled.dart';
import '../component_themes.dart';
import '../shapes.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'charts.dart';
import 'pressable.dart';
import 'tag.dart';

export 'package:ui_core/ui_core.dart' show RawStatGroup, RawStatValuePart;

/// A number with a label, such as "Kept 23/28", with an optional change and a
/// small line of earlier values.
///
/// Put several side by side in a [MinimalStatRow]. In a grid of your own, a
/// [RawStatGroup] around them gives their values the same size.
///
/// ```dart
/// MinimalStat(label: 'Kept', value: '23/28', delta: '4', deltaUp: true)
/// ```
class MinimalStat extends StatelessWidget {
  /// The [value], labelled [label].
  const MinimalStat({
    super.key,
    required this.label,
    required this.value,
    this.delta,
    this.deltaUp = true,
    this.deltaGood,
    this.detail,
    this.icon,
    this.tone,
    this.spark,
    this.valueParts,
    this.footnote,
    this.historySummary,
    this.large = false,
    this.weight = 1,
    this.selected = false,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The label, shown in capitals.
  final String label;

  /// The value as text, such as `23/28`.
  final String value;

  /// How much it changed, as text such as `12%`. A plus or minus in it is
  /// dropped; [deltaUp] gives the direction.
  final String? delta;

  /// Whether it went up.
  final bool deltaUp;

  /// Whether the change is good, which makes it green, or else red. When null,
  /// up is good.
  final bool? deltaGood;

  /// A note after the change, such as `vs last week`.
  final String? detail;

  /// An icon beside the label. A [MinimalStatRow.joined] doesn't show it.
  final Widget? icon;

  /// What the value means, which gives it its colour; null is the text colour.
  final MinimalTone? tone;

  /// Earlier values, drawn as a small line below.
  final List<double>? spark;

  /// The value in parts, so that its units are smaller. A screen reader reads
  /// [value].
  final List<RawStatValuePart>? valueParts;

  /// A last line, such as `Updated 5 min ago`.
  final String? footnote;

  /// What a screen reader reads for the line of [spark], such as `rising for 6
  /// weeks`.
  final String? historySummary;

  /// Whether the value is larger, for the most important one of a page. Not in
  /// a [MinimalStatRow.joined].
  final bool large;

  /// Its share of the width in a [MinimalStatRow.joined].
  final double weight;

  /// Whether it is the selected one, such as the current filter. In a
  /// [MinimalStatRow.joined] it then has a line below it.
  final bool selected;

  /// Called when pressed; null for one that can't be pressed.
  final VoidCallback? onPressed;

  /// The width of the line below a selected one.
  static const double footWidth = 2;

  /// The text style of the value, smaller when [joined].
  static TextStyle valueStyleOf(MinimalThemeData t, {bool joined = false}) =>
      joined
      ? _resized(t.giant, 20, 26, -0.5)
      : _resized(t.giant, 22, 28, -0.4);

  /// [style] in another size, with its word spacing to match.
  static TextStyle _resized(
    TextStyle style,
    double size,
    double lineHeight,
    double tracking,
  ) {
    final gap = style.wordSpacing;
    final from = style.fontSize;
    return style.copyWith(
      fontSize: size,
      height: lineHeight / size,
      letterSpacing: tracking,
      wordSpacing: gap == null || from == null ? null : gap * size / from,
    );
  }

  /// [delta] without its plus or minus.
  static String magnitude(String delta) =>
      delta.replaceFirst(RegExp(r'^[+\-−±]\s*'), '');

  /// The padding of a tile.
  static const EdgeInsets _tilePadding = EdgeInsets.fromLTRB(14, 12, 14, 14);

  /// The padding in a joined row.
  static const EdgeInsets _cellPadding = EdgeInsets.fromLTRB(12, 10, 12, 12);

  /// The width the value needs on one line.
  double _need(BuildContext context, {required bool joined}) {
    final t = context.minimalTheme;
    final so = RawStyleOf([this.style, t.components.stat], const {});
    final room = so.paddingIn(context);
    final style = _valued(
      t,
      joined
          ? valueStyleOf(t, joined: true)
          : large
          ? t.giant
          : valueStyleOf(t),
      so,
    );
    final painter = TextPainter(
      text: TextSpan(text: value, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width +
        (joined
            ? (room ?? _cellPadding).horizontal
            : (room ?? _tilePadding).horizontal + 2 * t.hairline);
  }

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// Its style, over [MinimalComponentThemes.stat]. `foregroundColor` and
  /// `textStyle` are the value's. In a [MinimalStatRow.joined] only these,
  /// `padding`, `overlayColor` and `tapTargetSize` count.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  /// The text style of the value.
  TextStyle _valued(MinimalThemeData t, TextStyle own, RawStyleOf so) {
    final layered = so.textStyle;
    final inked = _inked(t, layered == null ? own : own.merge(layered));
    final ink = so.foregroundColor;
    return ink == null ? inked : inked.c(ink);
  }

  @override
  Widget build(BuildContext context) {
    final place = _JoinedScope.of(context);
    final signed = delta;
    // One node: the label, then the figure, its change, the comparison, the
    // sparkline's phrase and the footnote, in the reader's words.
    final stat = RawStat(
      label: label,
      value: value,
      valueParts: valueParts,
      change: signed == null ? null : magnitude(signed),
      trend: signed == null
          ? null
          : deltaUp
          ? RawStatTrend.up
          : RawStatTrend.down,
      // deltaGood owns the colour: a rise is good unless it says otherwise.
      increaseIsPositive: (deltaGood ?? deltaUp) == deltaUp,
      comparison: detail,
      footnote: footnote,
      history: spark,
      historySummary: historySummary,
      builder: (context, d) =>
          place != null ? _cell(context, place, d) : _tile(context, d),
    );
    final tap = onPressed;
    if (tap == null) {
      return MergeSemantics(
        child: Semantics(selected: selected ? true : null, child: stat),
      );
    }
    final t = context.minimalTheme;
    final so = RawStyleOf(
      [style, t.components.stat],
      {if (selected) WidgetState.selected},
    );
    // The control takes the stat's node: one button that says the label and
    // the whole sentence.
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: tap,
      shape: place == null
          ? so.outlineOr(t, RawCorner.medium, t.shapes.medium)
          : null,
      radius: place == null ? null : 0,
      style: so.press,
      selected: selected,
      child: stat,
    );
  }

  /// The colours of a change: for its text, and for the line of [spark].
  static (Color, Color) _deltaInks(MinimalThemeData t, RawStatDetails d) =>
      switch (d.sentiment) {
        RawStatSentiment.positive => (t.successText, t.success),
        RawStatSentiment.negative => (t.destructiveText, t.destructive),
        RawStatSentiment.neutral => (t.mutedForeground, t.primary),
      };

  /// The value, with its units smaller.
  static Widget _figure(
    MinimalThemeData t,
    TextStyle style,
    RawStatDetails d,
  ) => RawStatValue(
    fit: true,
    child: Text.rich(
      TextSpan(
        children: [
          for (final part in d.valueParts)
            TextSpan(
              text: part.text,
              style: part.isUnit
                  ? TextStyle(
                      fontSize: style.fontSize! * 0.6,
                      letterSpacing: 0,
                      color: t.mutedForeground,
                    )
                  : null,
            ),
        ],
      ),
      style: style,
    ),
  );

  Widget _tile(BuildContext context, RawStatDetails d) {
    final t = context.minimalTheme;
    final so = RawStyleOf(
      [style, t.components.stat],
      {if (selected) WidgetState.selected},
    );
    final face = so.outlineOr(t, RawCorner.medium, t.shapes.medium);
    final change = d.change;
    // Words and the arrow glyph take the tone's ink; the sparkline's line
    // is a mark, so it keeps the fill.
    final (deltaColor, deltaMark) = _deltaInks(t, d);
    final foot = d.footnote;
    final valueStyle = large ? t.giant : valueStyleOf(t);
    final note = detail;
    final series = spark;
    final glyph = icon;

    final tile = Container(
      padding: so.paddingIn(context) ?? _tilePadding,
      constraints: so.boxConstraints(),
      decoration: minimalFrame(
        face,
        fill: so.backgroundColor ?? t.card,
        side: so.side ?? minimalLineSide(so.sideColor ?? t.border, t.hairline),
        shadows: so.lift(t, null),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  upperCaseFor(label, Localizations.maybeLocaleOf(context)),
                  semanticsLabel: label,
                  style: t.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (glyph != null) ...[
                const SizedBox.square(dimension: MinimalSpacing.s4),
                minimalGlyph(
                  glyph,
                  size: so.iconSize ?? MinimalIconSize.i14,
                  color: so.iconColor ?? t.textTertiary,
                ),
              ],
            ],
          ),
          const SizedBox.square(dimension: MinimalSpacing.s4),
          // Whole, at its size: a row too narrow for it stacks its figures
          // rather than shrink one.
          _figure(t, _valued(t, valueStyle, so), d),
          if (change != null || note != null) ...[
            const SizedBox.square(dimension: MinimalSpacing.s4),
            Wrap(
              spacing: MinimalSpacing.s8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (change != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Mirrored right to left, where time (a
                      // sparkline's too) runs from the right.
                      MinimalIcon(
                        deltaUp
                            ? LucideIcons.arrowUpRightDir
                            : LucideIcons.arrowDownRightDir,
                        size: MinimalIconSize.i14,
                        color: deltaColor,
                      ),
                      const SizedBox.square(dimension: MinimalSpacing.s2),
                      Text(change, style: t.mono.medium.c(deltaColor)),
                    ],
                  ),
                if (note != null) Text(note, style: t.caption),
              ],
            ),
          ],
          if (series != null) ...[
            const SizedBox.square(dimension: MinimalSpacing.s8),
            MinimalSparkline(
              series,
              height: 28,
              color: change != null ? deltaMark : t.primary,
            ),
          ],
          if (foot != null) ...[
            const SizedBox.square(dimension: MinimalSpacing.s8),
            Text(foot, style: t.caption),
          ],
        ],
      ),
    );

    return tile;
  }

  Widget _cell(BuildContext context, _JoinedScope place, RawStatDetails d) {
    final t = context.minimalTheme;
    final change = d.signedChange;
    final note = detail;
    final series = spark;
    final foot = d.footnote;
    // The signed figure is words: the tone's ink. The sparkline is a mark
    // and keeps the fill.
    final (deltaColor, deltaMark) = _deltaInks(t, d);
    final so = RawStyleOf(
      [style, t.components.stat],
      {if (selected) WidgetState.selected},
    );
    final cell = Padding(
      padding: so.paddingIn(context) ?? _cellPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            upperCaseFor(label, Localizations.maybeLocaleOf(context)),
            semanticsLabel: label,
            style: selected ? t.label.medium.c(t.foreground) : t.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox.square(dimension: MinimalSpacing.s2),
          _figure(
            t,
            _valued(t, valueStyleOf(t, joined: true).c(t.foreground), so),
            d,
          ),
          if (change != null || note != null)
            Text.rich(
              TextSpan(
                children: [
                  if (change != null)
                    TextSpan(
                      text: change,
                      style: t.mono
                          .copyWith(fontSize: 11.5)
                          .medium
                          .c(deltaColor),
                    ),
                  if (change != null && note != null) const TextSpan(text: ' '),
                  if (note != null) TextSpan(text: note, style: t.caption),
                ],
              ),
              style: t.caption,
              // One line, however large the text: a cell of a strip keeps
              // the strip's height.
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          if (series != null) ...[
            const SizedBox.square(dimension: MinimalSpacing.s4),
            MinimalSparkline(
              series,
              height: 26,
              color: change != null ? deltaMark : t.primary,
            ),
          ],
          if (foot != null)
            Text(
              foot,
              style: t.caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
    final body = !selected
        ? cell
        : CustomPaint(
            painter: _FootPainter(
              color: t.foreground,
              width: footWidth,
              // The strip's corner inside its rim, where the cell meets it.
              corner: MinimalShapes.radiusOf(
                MinimalShapes.inset(t.shapes.medium, t.hairline),
              ),
              bottomStart: place.bottomStart,
              bottomEnd: place.bottomEnd,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
            child: cell,
          );
    return body;
  }

  /// [style] in the colour of [tone].
  TextStyle _inked(MinimalThemeData t, TextStyle style) => switch (tone) {
    null => style,
    MinimalTone.neutral => style.c(t.foreground),
    final named => style.c(t.tone(named).foreground),
  };

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value))
      ..add(StringProperty('delta', delta, defaultValue: null))
      ..add(FlagProperty('deltaUp', value: deltaUp, ifFalse: 'deltaUp: false'))
      ..add(
        DiagnosticsProperty<bool>('deltaGood', deltaGood, defaultValue: null),
      )
      ..add(StringProperty('detail', detail, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(EnumProperty<MinimalTone>('tone', tone, defaultValue: null))
      ..add(IterableProperty<double>('spark', spark, defaultValue: null))
      ..add(
        IterableProperty<RawStatValuePart>(
          'valueParts',
          valueParts,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('footnote', footnote, defaultValue: null))
      ..add(
        StringProperty('historySummary', historySummary, defaultValue: null),
      )
      ..add(FlagProperty('large', value: large, ifTrue: 'large'))
      ..add(DoubleProperty('weight', weight, defaultValue: 1))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// Several stats side by side, as tiles of the same height. When a value
/// doesn't fit, they stand two in a row or below each other.
///
/// ```dart
/// MinimalStatRow(children: [streak, kept])
/// ```
class MinimalStatRow extends StatelessWidget {
  /// Tiles with a gap between them.
  const MinimalStatRow({super.key, required this.children}) : joined = false;

  /// Two to four stats in one frame, with lines between them.
  /// [MinimalStat.weight] sets their widths.
  ///
  /// ```dart
  /// MinimalStatRow.joined(children: [revenue, orders, late])
  /// ```
  const MinimalStatRow.joined({super.key, required this.children})
    : joined = true;

  /// The stats.
  final List<Widget> children;

  /// Whether they share one frame.
  final bool joined;

  /// The gap between two tiles.
  static const double _tileGap = MinimalSpacing.s8;

  @override
  Widget build(BuildContext context) {
    // A const list's length is not a constant, so the count is checked
    // here rather than in the constructor.
    assert(
      !joined || (children.length >= 2 && children.length <= 4),
      'a joined row holds two to four figures',
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = _rows(context, constraints.maxWidth);
        return joined ? _strip(context, rows) : _tiles(rows);
      },
    );
  }

  static double _weightOf(Widget child) =>
      child is MinimalStat ? child.weight : 1;

  /// [children] in rows, so that every value fits.
  List<List<Widget>> _rows(BuildContext context, double width) {
    final n = children.length;
    List<List<Widget>> split(int across) => [
      for (var i = 0; i < n; i += across)
        children.sublist(i, math.min(i + across, n)),
    ];
    if (n < 2 || !width.isFinite) return split(math.max(n, 1));
    final hairline = context.minimalTheme.hairline;
    final need = <Widget, double>{
      for (final child in children)
        if (child is MinimalStat) child: child._need(context, joined: joined),
    };
    bool fits(List<Widget> row) {
      // A strip's cells share what its rim and their rules leave, by
      // weight; tiles share what their gaps leave, evenly.
      final room = joined
          ? width - (row.length + 1) * hairline
          : width - (row.length - 1) * _tileGap;
      final weights = row.fold(0.0, (sum, c) => sum + _weightOf(c));
      return row.every((c) {
        final share = room * (joined ? _weightOf(c) / weights : 1 / row.length);
        return (need[c] ?? 0) <= share;
      });
    }

    for (final across in [n, if (n == 4) 2]) {
      final rows = split(across);
      if (rows.every(fits)) return rows;
    }
    return split(1);
  }

  /// One row of stats. [strip] is for a shared frame, [last] for its lowest
  /// row.
  Widget _row(
    List<Widget> row,
    Widget gap, {
    bool strip = false,
    bool last = false,
  }) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < row.length; i++) ...[
          if (i > 0) gap,
          Expanded(
            flex: strip ? (_weightOf(row[i]) * 100).round() : 1,
            child: strip
                ? _JoinedScope(
                    bottomStart: last && i == 0,
                    bottomEnd: last && i == row.length - 1,
                    child: row[i],
                  )
                : row[i],
          ),
        ],
      ],
    ),
  );

  Widget _tiles(List<List<Widget>> rows) {
    const gap = SizedBox.square(dimension: _tileGap);
    if (rows.length == 1) return _row(rows.single, gap);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) gap,
          _row(rows[i], gap),
        ],
      ],
    );
  }

  Widget _strip(BuildContext context, List<List<Widget>> rows) {
    final t = context.minimalTheme;
    final rule = ColoredBox(color: t.border);
    final across = SizedBox(width: t.hairline, child: rule);
    final down = SizedBox(height: t.hairline, child: rule);
    return Container(
      decoration: minimalFrame(
        t.shapes.medium,
        side: minimalLineSide(t.border, t.hairline),
      ),
      child: ClipPath(
        // Inside the border, so a pressed corner cell's wash keeps the
        // strip's corners.
        clipper: ShapeBorderClipper(
          shape: MinimalShapes.inset(t.shapes.medium, t.hairline),
          textDirection: Directionality.of(context),
        ),
        child: rows.length == 1
            ? _row(rows.single, across, strip: true, last: true)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    if (i > 0) down,
                    _row(
                      rows[i],
                      across,
                      strip: true,
                      last: i == rows.length - 1,
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<bool>('joined', joined));
  }
}

/// Tells a stat that it is in a shared frame, and in which corner.
class _JoinedScope extends InheritedWidget {
  const _JoinedScope({
    required this.bottomStart,
    required this.bottomEnd,
    required super.child,
  });

  /// Whether it is in the bottom corner at the start.
  final bool bottomStart;

  /// Whether it is in the bottom corner at the end.
  final bool bottomEnd;

  static _JoinedScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_JoinedScope>();

  @override
  bool updateShouldNotify(_JoinedScope oldWidget) =>
      oldWidget.bottomStart != bottomStart || oldWidget.bottomEnd != bottomEnd;
}

/// Paints the line below a selected stat.
class _FootPainter extends CustomPainter {
  const _FootPainter({
    required this.color,
    required this.width,
    required this.corner,
    required this.bottomStart,
    required this.bottomEnd,
    required this.rtl,
  });

  final Color color;
  final double width;

  /// The corner radius of the frame.
  final double corner;
  final bool bottomStart;
  final bool bottomEnd;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= width) return;
    final reach = math.min(corner, math.min(w, h) / 2);
    // Each side stands in from a strip's round bottom corner by its radius,
    // where the bottom edge runs straight again.
    final left = (rtl ? bottomEnd : bottomStart) ? reach : 0.0;
    final right = (rtl ? bottomStart : bottomEnd) ? reach : 0.0;
    if (w - right <= left) return;
    canvas.drawRect(
      Rect.fromLTRB(left, h - width, w - right, h),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_FootPainter old) =>
      old.color != color ||
      old.width != width ||
      old.corner != corner ||
      old.bottomStart != bottomStart ||
      old.bottomEnd != bottomEnd ||
      old.rtl != rtl;
}
