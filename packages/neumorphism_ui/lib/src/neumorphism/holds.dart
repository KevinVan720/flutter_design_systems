// Groups and records on softly raised slabs, with engraved separators.

import 'dart:math' as math;

import 'component_themes.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'controls.dart';
import 'frames.dart';
import 'heads.dart';
import 'helpers/group_rows.dart';
import 'helpers/part_layout.dart';
import 'ornaments.dart';
import 'rows.dart';
import 'theme.dart';
import 'helpers/out_of_use.dart';
import 'helpers/slot.dart';
import 'helpers/state_bleed.dart';
import 'helpers/moulded.dart';
import 'styled.dart';
import 'helpers/icon_slot.dart';

/// A line between rows or sections.
///
/// ```dart
/// NeumorphicDivider(space: 24)
/// ```
class NeumorphicDivider extends StatelessWidget {
  /// A line with [space] for its height.
  const NeumorphicDivider({
    super.key,
    this.style,
    this.space = 16,
    this.indent = 0,
    this.endIndent = 0,
  }) : assert(space >= 2),
       assert(indent >= 0),
       assert(endIndent >= 0);

  /// The height of the line with the space round it.
  final double space;

  /// The space before the line.
  final double indent;

  /// The space after the line.
  final double endIndent;

  /// The style; it overrides [NeumorphicThemeData.dividerStyle]. Uses only `side` and `padding`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.dividerStyle,
    ], NeumorphicStatesScope.of(context));
    final height = 2 * (look.side?.width ?? neumorphicRuleWidth);
    return ExcludeSemantics(
      child: Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            EdgeInsetsDirectional.fromSTEB(
              indent,
              math.max(0.0, (space - height) / 2),
              endIndent,
              math.max(0.0, (space - height) / 2),
            ),
        child: NeumorphicEngraved(style: style),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('space', space, defaultValue: 16))
      ..add(DoubleProperty('indent', indent, defaultValue: 0))
      ..add(DoubleProperty('endIndent', endIndent, defaultValue: 0));
  }
}

/// Rows on a card, such as in settings, with a title and a text below the rows.
///
/// ```dart
/// NeumorphicListSection(label: Text('Account'), children: [NeumorphicListTile(title: Text('Profile'), onPressed: open)])
/// ```
class NeumorphicListSection extends StatelessWidget {
  /// A card with [children].
  const NeumorphicListSection({
    super.key,
    this.style,
    this.label,
    this.footer,
    required this.children,
  });

  /// The style; it overrides [NeumorphicThemeData.cardStyle].
  final NeumorphicStyle? style;

  /// The title.
  final Widget? label;

  /// The text below the rows.
  final Widget? footer;

  /// The rows.
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: NeumorphicColumn(
      gap: 8,
      children: [
        NeumorphicSlab(
          style: style,
          child: NeumorphicColumn(
            gap: 12,
            children: [
              if (label != null) NeumorphicSectionHeader(title: label!),
              // Each row is a band of the card, from its rule down to the next: its lift and its press go round the
              // whole band and follow the card's corners where it meets them.
              for (final (i, child) in children.indexed)
                NeumorphicGroupRowScope(
                  top: i == 0 && label == null,
                  bottom: i == children.length - 1,
                  gap: 12,
                  child: child,
                ),
            ],
          ),
        ),
        if (footer != null)
          neumorphicText(
            footer!,
            style: NeumorphicTheme.of(context).textTheme.caption,
          ),
      ],
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('footer', footer, defaultValue: null));
  }
}

/// A section that opens and closes with a press on its title. In a [NeumorphicAccordion] it is one of its sections,
/// named by its [value].
///
/// ```dart
/// NeumorphicDisclosure(title: Text('What is included?'), child: Text(details))
/// ```
class NeumorphicDisclosure extends StatefulWidget {
  /// A section with [title] and [child].
  const NeumorphicDisclosure({
    super.key,
    this.style,
    this.autofocus = false,
    required this.title,
    this.subtitle,
    required this.child,
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpansionChanged,
    this.enabled = true,
    this.isFirst = false,
    this.focusNode,
    this.value,
    this.headingLevel,
  });

  /// What stands for it in a [NeumorphicAccordion]. If null, it keeps by itself whether it is open.
  final Object? value;

  /// The level of the title as a heading, from 1 to 6, for a screen reader. Null uses that of the
  /// [NeumorphicAccordion]; without one the title isn't a heading.
  final int? headingLevel;

  /// The title, usually a [Text].
  final Widget title;

  /// A second text below the title.
  final Widget? subtitle;

  /// The content shown while it is open.
  final Widget child;

  /// Whether it is open at first, if you don't give [expanded].
  final bool initiallyExpanded;

  /// Whether it is open, if you keep the state yourself; null lets it keep its own.
  final bool? expanded;

  /// Called when it opens or closes.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it has no line above it. In a [NeumorphicList] or a [NeumorphicRailSet], the first row knows it by itself.
  final bool isFirst;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [NeumorphicThemeData.disclosureStyle].
  ///
  /// Doesn't use `sideColor`. Also uses `overlayColor` and `tapTargetSize`.
  final NeumorphicStyle? style;
  @override
  State<NeumorphicDisclosure> createState() => _NeumorphicDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: false,
        ),
      )
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(DiagnosticsProperty<bool>('isFirst', isFirst, defaultValue: false))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      )
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _NeumorphicDisclosureState extends State<NeumorphicDisclosure> {
  final _ownFocus = FocusNode();
  FocusNode get _headFocus => widget.focusNode ?? _ownFocus;

  @override
  void dispose() {
    _ownFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final motion = NeumorphicMotion.of(context);
    final section = _NeumorphicAccordionScope.maybeOf(context);
    final enabled =
        widget.enabled &&
        (widget.expanded == null || widget.onExpansionChanged != null);
    // The rule over the head takes the style's side.
    final rule = neumorphicStyleOf([
      widget.style,
      t.disclosureStyle,
    ], const {}).side;
    final words = neumorphicStringOf(widget.title);
    // Unstyled, the title and the chevron stay on the column's keylines and
    // the head's raised slab (hover, focus, press) reaches the head's padding
    // past them on each side.
    final bleed =
        neumorphicStyleOf([
              widget.style,
              t.disclosureStyle,
            ], const {}).padding(Directionality.of(context)) ==
            null
        ? 14.0
        : 0.0;
    return NeumorphicRuled(
      rule: !NeumorphicListPosition.isFirst(context, widget.isFirst),
      style: rule == null
          ? null
          : NeumorphicStyle(side: WidgetStatePropertyAll(rule)),
      child: RawDisclosure(
        value: widget.value,
        expanded: widget.expanded,
        initiallyExpanded: widget.initiallyExpanded,
        onExpansionChanged: widget.onExpansionChanged,
        enabled: enabled,
        heading: section != null || widget.headingLevel != null,
        headingLevel: widget.headingLevel ?? section?.headingLevel,
        regionLabel: words,
        // The child keeps its state (what was typed in it) while it is hidden.
        maintainState: true,
        motion: RawMotion.timed(duration: motion.move, curve: motion.enter),
        layoutBuilder: (context, header, body) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [header, ?body],
        ),
        headerBuilder: (context, details) => StateBleed(
          by: bleed,
          child: NeumorphicTap(
            autofocus: widget.autofocus,
            // Words that are no plain text say themselves.
            semanticLabel: words == null
                ? null
                : [words, ?neumorphicStringOf(widget.subtitle)].join(', '),
            focusNode: _headFocus,
            onPressed: details.toggle,
            style: widget.style,
            themeStyle: t.disclosureStyle,
            child: NeumorphicOutOfUse(
              off: !enabled,
              // On the column's keyline, as every ruled row's words are: 6 in, its title would stand off the rows
              // beside it.
              child: Builder(
                builder: (context) {
                  final look = neumorphicStyleOf(
                    [widget.style, t.disclosureStyle],
                    {
                      ...NeumorphicStatesScope.of(context),
                      if (details.isExpanded) WidgetState.selected,
                    },
                  );
                  return Padding(
                    padding:
                        look.padding(Directionality.of(context)) ??
                        const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              neumorphicText(
                                widget.title,
                                style: t.textTheme.title
                                    .merge(look.textStyle)
                                    .copyWith(color: look.foregroundColor),
                              ),
                              if (widget.subtitle != null)
                                neumorphicText(
                                  widget.subtitle!,
                                  style: t.textTheme.caption
                                      .merge(look.textStyle)
                                      .copyWith(color: look.foregroundColor),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        AnimatedRotation(
                          turns: details.isExpanded ? .5 : 0,
                          duration: motion.move,
                          child: neumorphicGlyph(
                            context,
                            RawGlyph.expand,
                            color: look.foregroundColor ?? t.colors.text,
                            size: look.iconSize ?? 20,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        bodyBuilder: (context, details) => AnimatedBuilder(
          animation: details.animation,
          // The body comes down from under the head: cut along its foot while it moves, never at its sides or once
          // open, where a raised part inside casts past the body's box. One clip throughout, off once open: a tree
          // that changed shape would drop the body's state (what was typed in it).
          builder: (context, child) {
            final value = details.animation.value.clamp(0.0, 1.0);
            return ClipRect(
              clipper: const _FootCut(),
              clipBehavior: value >= 1 ? Clip.none : Clip.hardEdge,
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: value,
                child: child,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: DefaultTextStyle.merge(
              style: t.textTheme.body,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Sections that open and close, several at once or, if [multiple] is false, one at a time.
///
/// Give each [NeumorphicDisclosure] a `value`. The accordion keeps which ones are open, unless you set [expanded]. The
/// up and down arrow keys, Home and End move between the titles.
///
/// ```dart
/// NeumorphicAccordion<String>(multiple: false, children: const [NeumorphicDisclosure(value: 'shipping', title: Text('Shipping'), child: Text('Three days.')), NeumorphicDisclosure(value: 'returns', title: Text('Returns'), child: Text('Thirty days.'))])
/// ```
class NeumorphicAccordion<T> extends StatelessWidget {
  /// An accordion of [children], usually [NeumorphicDisclosure]s.
  const NeumorphicAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.headingLevel,
  });

  /// The sections, in order.
  final List<Widget> children;

  /// The values of the open sections. If null, the accordion keeps them itself.
  final Set<T>? expanded;

  /// The values of the sections that are open at first, if [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open sections when one opens or closes.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections can be open at once.
  final bool multiple;

  /// Whether the open section can be closed when [multiple] is false.
  final bool collapsible;

  /// The level of the titles as headings, from 1 to 6. A section's own `headingLevel` comes first.
  final int? headingLevel;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _NeumorphicAccordionScope(
      headingLevel: headingLevel,
      child: NeumorphicList(children: children),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'not collapsible',
        ),
      )
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

// Tells a NeumorphicDisclosure it is a section of a NeumorphicAccordion: a heading, at the accordion's level.
class _NeumorphicAccordionScope extends InheritedWidget {
  const _NeumorphicAccordionScope({
    required this.headingLevel,
    required super.child,
  });

  final int? headingLevel;

  static _NeumorphicAccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NeumorphicAccordionScope>();

  @override
  bool updateShouldNotify(_NeumorphicAccordionScope old) =>
      headingLevel != old.headingLevel;
}

/// A clip that cuts only the bottom of a box.
class _FootCut extends CustomClipper<Rect> {
  const _FootCut();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-size.width, -size.width, size.width * 2, size.height);

  @override
  bool shouldReclip(_FootCut oldClipper) => false;
}

/// A column of a [NeumorphicTable].
@immutable
class NeumorphicTableColumn {
  /// A column with [label].
  const NeumorphicTableColumn({
    required this.label,
    this.numeric = false,
    this.flex = 1,
  }) : assert(flex > 0);

  /// The label above the column.
  final Widget label;

  /// Whether it holds numbers, which are then at the end of the column.
  final bool numeric;

  /// Its share of the width.
  final int flex;
}

/// A row of a [NeumorphicTable], with a cell for each column.
@immutable
class NeumorphicTableRow {
  /// A row of [cells].
  const NeumorphicTableRow(
    this.cells, {
    this.onPressed,
    this.selected = false,
    this.key,
    this.semanticLabel,
  });

  /// The content of each cell: a widget, or anything else as text.
  final List<Object> cells;

  /// Called when it is pressed; null for a row that can't be pressed.
  final VoidCallback? onPressed;

  /// Whether it is selected.
  final bool selected;

  /// The key of the row.
  final Key? key;

  /// What a screen reader reads for the row; null reads its cells.
  final String? semanticLabel;
}

/// A simple table. For one whose rows can be sorted and selected, use [NeumorphicDataTable].
///
/// ```dart
/// NeumorphicTable(columns: const [NeumorphicTableColumn(label: Text('Item')), NeumorphicTableColumn(label: Text('Paid'), numeric: true)], rows: const [NeumorphicTableRow(['Dinner', '84.00'])])
/// ```
class NeumorphicTable extends StatelessWidget {
  /// A table with [columns] and [rows].
  const NeumorphicTable({
    super.key,
    this.style,
    required this.columns,
    required this.rows,
    this.semanticLabel,
    this.stackBelow = 520,
  });

  /// The style; it overrides [NeumorphicThemeData.cardStyle].
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The columns, in order.
  final List<NeumorphicTableColumn> columns;

  /// The rows, in order.
  final List<NeumorphicTableRow> rows;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The width below which each row becomes a card, with the label of the column beside each value.
  final double stackBelow;

  Widget _cell(BuildContext context, Object? cell, int index) {
    final column = columns[index];
    final t = NeumorphicTheme.of(context);
    final style = column.numeric ? t.textTheme.body.tabular : t.textTheme.body;
    return Align(
      alignment: column.numeric
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: DefaultTextStyle.merge(
        style: style,
        child: cell is Widget
            ? cell
            : Text(
                cell?.toString() ?? '',
                textAlign: column.numeric ? TextAlign.end : TextAlign.start,
              ),
      ),
    );
  }

  /// A value in such a card, at the end of its line.
  Widget _stackedValue(BuildContext context, Object? cell, int index) {
    final t = NeumorphicTheme.of(context);
    return DefaultTextStyle.merge(
      style: columns[index].numeric
          ? t.textTheme.body.tabular
          : t.textTheme.body,
      child: cell is Widget
          ? cell
          : Text(cell?.toString() ?? '', textAlign: TextAlign.end),
    );
  }

  /// The text of [cell] after the label of its column.
  String _under(int index, Object cell) =>
      '${neumorphicStringOf(columns[index].label) ?? ''}: $cell';

  /// What a screen reader reads for a [row] that can be pressed; null if a cell isn't a text. It then reads one cell
  /// after the other.
  String? _spoken(NeumorphicTableRow row) {
    if (row.semanticLabel case final label?) return label;
    final cells = row.cells.take(columns.length);
    return cells.any((cell) => cell is Widget)
        ? null
        : [for (final (i, cell) in cells.indexed) _under(i, cell)].join(', ');
  }

  /// A cell that a screen reader reads by itself, with the label of its column.
  Widget _heard(NeumorphicTableRow row, int index, Widget child) {
    if (row.onPressed == null || _spoken(row) != null) return child;
    final cell = index < row.cells.length ? row.cells[index] : null;
    return switch (cell) {
      null => child,
      Widget() => Semantics(
        label: neumorphicStringOf(columns[index].label),
        child: child,
      ),
      _ => Semantics(
        label: _under(index, cell),
        excludeSemantics: true,
        child: child,
      ),
    };
  }

  Widget _row(
    BuildContext context,
    NeumorphicTableRow row,
    Widget content, {
    required bool first,
  }) {
    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: content,
    );
    final face = row.selected
        ? NeumorphicSurface(
            style: style,
            themeStyle: NeumorphicTheme.of(context).cardStyle,
            cast: NeumorphicSurfaceLevel.groove,
            outlined: true,
            child: body,
          )
        : body;
    return NeumorphicRuled(
      key: row.key,
      rule: !first,
      child: row.onPressed == null
          ? Semantics(selected: row.selected, child: face)
          : NeumorphicTap(
              onPressed: row.onPressed,
              semanticLabel: _spoken(row),
              mergeSemantics: false,
              selected: row.selected,
              child: face,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(
      columns.isNotEmpty || rows.isEmpty,
      'Rows need at least one column.',
    );
    assert(
      rows.every((row) => row.cells.length <= columns.length),
      'A row has more cells than columns.',
    );
    final t = NeumorphicTheme.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, box) {
          if (columns.isEmpty) return const SizedBox.shrink();
          final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
          final threshold =
              (columns.length * 140.0).clamp(stackBelow, double.infinity) *
              scale;
          final stacked = !box.hasBoundedWidth || box.maxWidth < threshold;
          Widget line(List<Widget> cells) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < cells.length; i++) ...[
                if (i > 0) const SizedBox(width: 16),
                Expanded(flex: columns[i].flex, child: cells[i]),
              ],
            ],
          );
          return NeumorphicColumn(
            gap: 0,
            children: [
              if (!stacked)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  child: line([
                    for (final column in columns)
                      Semantics(
                        header: true,
                        child: neumorphicText(
                          column.label,
                          style: t.textTheme.caption,
                          textAlign: column.numeric
                              ? TextAlign.end
                              : TextAlign.start,
                        ),
                      ),
                  ]),
                ),
              for (var r = 0; r < rows.length; r++)
                _row(
                  context,
                  rows[r],
                  // A labelled card: each column's name and its value share a line, the value at the end, and
                  // the value drops under its name only when the two can't fit.
                  stacked
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < columns.length; i++) ...[
                              if (i > 0) const SizedBox(height: 8),
                              NeumorphicSplit(
                                start: neumorphicText(
                                  columns[i].label,
                                  style: t.textTheme.caption,
                                ),
                                end: _stackedValue(
                                  context,
                                  i < rows[r].cells.length
                                      ? rows[r].cells[i]
                                      : null,
                                  i,
                                ),
                              ),
                            ],
                          ],
                        )
                      : line([
                          for (var i = 0; i < columns.length; i++)
                            _heard(
                              rows[r],
                              i,
                              _cell(
                                context,
                                i < rows[r].cells.length
                                    ? rows[r].cells[i]
                                    : null,
                                i,
                              ),
                            ),
                        ]),
                  // Stacked records are ruled apart as rows are: unruled, every record after a chosen one
                  // floated loose on the wall.
                  first: r == 0,
                ),
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<NeumorphicTableColumn>('columns', columns))
      ..add(IterableProperty<NeumorphicTableRow>('rows', rows))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('stackBelow', stackBelow, defaultValue: 520));
  }
}
