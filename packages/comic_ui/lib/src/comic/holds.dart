/// Cards, list sections, the accordion and the table.
library;

import 'package:ui_core/ui_core.dart'
    show RawAccordion, RawCorner, RawDisclosure, RawMotion;
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'frames.dart';
import 'parts/row_frame.dart';
import 'parts/lettering.dart' show comicDisplayFor;
import 'layout.dart';
import 'styled.dart';
import 'component_themes.dart';
import 'press.dart';
import 'rows.dart';
import 'theme.dart';
import 'overhang.dart';
import 'parts/style_guard.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/content.dart';
import 'parts/corners.dart';
import 'parts/glyph.dart';

import 'package:ui_core/ui_core.dart' show RawGlyph;

/// A card with a [title] and widgets below each other.
///
/// When cards beside each other have the same height, put a [ComicGrow] around
/// one of [children]. It fills the space left over, so that what follows it is
/// at the bottom.
///
/// ```dart
/// ComicCard(title: Text('This issue'), children: [ComicGrow(child: Text('Twelve pages')), ComicButton.text(child: Text('Read'))])
/// ```
class ComicCard extends StatelessWidget {
  /// A card with [title] and [children].
  const ComicCard({
    super.key,
    required this.title,
    required this.children,
    this.style,
  });

  /// Its style, over [ComicComponentThemes.panelStyle], then
  /// [ComicComponentThemes.cardStyle].
  final ComicStyle? style;

  /// The title.
  final Widget title;

  /// The content, below each other.
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ComicPanel(
    style: style,
    child: ComicColumn(
      gap: 12,
      children: [
        Semantics(
          header: true,
          child: comicText(
            title,
            comicDisplayFor(
              (comicTextOf(title) ?? ''),
              ComicTheme.of(context).type.panel,
              locale: Localizations.maybeLocaleOf(context),
            ),
          ),
        ),
        ...children,
      ],
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title));
  }
}

/// Rows in a box, with a line between them, such as a group of settings.
///
/// ```dart
/// ComicListSection(children: [ComicListTile(title: Text('First')), ComicListTile(title: Text('Second'))])
/// ```
class ComicListSection extends StatelessWidget {
  /// A box with the rows [children].
  const ComicListSection({
    super.key,
    this.style,
    required this.children,
    this.semanticLabel,
  });

  /// Its style, over [ComicComponentThemes.listSectionStyle], then
  /// [ComicComponentThemes.cardStyle].
  final ComicStyle? style;

  /// The rows.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      style,
      t.components.listSectionStyle,
      t.components.cardStyle,
    ], const {});
    final inset =
        (look.padding(Directionality.of(context)) ?? comicPanelInset(t))
            .resolve(Directionality.of(context));
    // The rows stand [_rowGap] inside the rim, as an open menu's do, and their fill takes the group's corner less
    // that inset: concentric, the first and last rows with the group's own corners. Each row reaches past the
    // group's padding to there while its words keep the padding; anything else in the group keeps the padding.
    final gap = math.min(_rowGap, math.min(inset.left, inset.right));
    // The first row's words stand as far below the rim as the last row's stand above it: a panel's own inset is
    // 2 px deeper at the foot on a desktop (20 over 22), which a group of rows would show as uneven ends.
    final end = math.max(0.0, math.max(inset.top, inset.bottom) - gap);
    final rows = comicInsetShape(
      comicPartShape(t, look, RawCorner.medium),
      comicBorderSide(t, look, t.colors.darkModeLine, 3).width + gap,
    );
    return Semantics(
      label: semanticLabel,
      child: ComicPanel(
        style: look.freeze(),
        bleed: true,
        child: Padding(
          padding: EdgeInsets.fromLTRB(inset.left, gap, inset.right, gap),
          child: ComicRowGroup(
            shape: rows,
            reach: EdgeInsets.only(
              left: inset.left - gap,
              right: inset.right - gap,
            ),
            ends: EdgeInsets.only(top: end, bottom: end),
            children: children,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// The space between the rows and the outline of the box.
const double _rowGap = 4;

/// A title that opens and closes the content below it.
///
/// Put several that belong together into a [ComicAccordion].
///
/// ```dart
/// ComicDisclosure(title: Text('More about this issue'), child: Text('The full story'))
/// ```
class ComicDisclosure extends StatefulWidget {
  /// A section with [title] and [child].
  const ComicDisclosure({
    super.key,
    this.style,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpansionChanged,
    this.focusNode,
    this.autofocus = false,
    this.value,
    this.headingLevel,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'a heading level is 1 to 6',
       );

  /// Its style, over [ComicComponentThemes.disclosureStyle].
  ///
  /// Doesn't use `backgroundColor`, `sideColor`, `side`, `shape`,
  /// `borderRadius` and `corners`. Also uses `tapTargetSize`.
  final ComicStyle? style;

  /// The title.
  final Widget title;

  /// What it shows when it is open.
  final Widget child;

  /// Whether it is open at first, when [expanded] is null.
  final bool initiallyExpanded;

  /// Whether it is open; when null, it keeps this itself.
  final bool? expanded;

  /// Called with the new state when the user opens or closes it.
  final ValueChanged<bool>? onExpansionChanged;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  /// Its value in a [ComicAccordion]. When null, the accordion doesn't open or
  /// close it.
  final Object? value;

  /// The title's heading level for a screen reader, 1 to 6. When null, it is a
  /// heading without a level in a [ComicAccordion], and none alone.
  final int? headingLevel;

  @override
  State<ComicDisclosure> createState() => _ComicDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        FlagProperty(
          'initiallyExpanded',
          value: initiallyExpanded,
          ifTrue: 'initiallyExpanded',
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
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _ComicDisclosureState extends State<ComicDisclosure> {
  _InAccordion? _place;
  var _told = (lit: false, shut: true);

  // Tells the accordion, after this frame, whether the heading is lit and
  // shut, so the rules it meets stand aside.
  void _tell({required bool lit, required bool shut}) {
    final place = _place;
    if (place == null || (lit: lit, shut: shut) == _told) return;
    _told = (lit: lit, shut: shut);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => place.rules.report(place.index, lit: lit, shut: shut),
    );
  }

  @override
  void dispose() {
    _tell(lit: false, shut: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duration = ComicMotion.of(context).state;
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      widget.style,
      t.components.disclosureStyle,
    ], const {});
    final place = _place = _InAccordion.placeOf(context);
    Widget ruled(Widget disclosure) => place == null
        ? ComicRuled(child: disclosure)
        : ListenableBuilder(
            listenable: place.rules,
            builder: (context, held) => ComicRuled(
              style: place.rules.hides(place.index) ? _ruleAside(t) : null,
              child: held!,
            ),
            child: disclosure,
          );
    return comicSized(
      look,
      ruled(
        RawDisclosure(
          value: widget.value,
          expanded: widget.expanded,
          initiallyExpanded: widget.initiallyExpanded,
          onExpansionChanged: widget.onExpansionChanged,
          heading: _InAccordion.of(context) || widget.headingLevel != null,
          headingLevel: widget.headingLevel,
          regionLabel: comicTextOf(widget.title),
          // The page's state change: the body grows open over it, none
          // under reduced motion.
          motion: duration == Duration.zero
              ? RawMotion.none
              : RawMotion.timed(duration: duration),
          layoutBuilder: (context, header, body) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [header, ?body],
          ),
          headerBuilder: (context, details) {
            // The lit plate bleeds past the keyline by the row's padding,
            // the title and the glyph padded back onto it: equal room round
            // them on every side, the words on the page's line.
            final pad =
                look.padding(Directionality.of(context)) ??
                const EdgeInsets.all(ComicSpace.near);
            final ltr = Directionality.of(context) == TextDirection.ltr;
            return ComicOverhang(
              start: ltr ? pad.left : pad.right,
              end: ltr ? pad.right : pad.left,
              child: ComicPressable(
                look: look,
                focusNode: widget.focusNode,
                autofocus: widget.autofocus,
                semanticLabel: comicTextOf(widget.title),
                onPressed: details.toggle,
                builder: (context, states) {
                  _tell(
                    lit: states.hovered || states.pressed || states.focused,
                    shut: !details.isExpanded,
                  );
                  return Padding(
                    padding: pad,
                    child: Row(
                      children: [
                        Expanded(
                          child: comicText(
                            widget.title,
                            comicTextStyle(t.type.title, look),
                          ),
                        ),
                        const SizedBox(width: ComicSpace.close),
                        ComicGlyph(
                          details.isExpanded
                              ? RawGlyph.collapse
                              : RawGlyph.expand,
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
          bodyBuilder: (context, details) => AnimatedBuilder(
            animation: details.animation,
            builder: (context, held) => ClipRect(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: details.animation.value.clamp(0.0, 1.0),
                child: held,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(bottom: ComicSpace.near),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

// Marks the disclosures of a ComicAccordion: their titles are headings.
class _InAccordion extends InheritedWidget {
  const _InAccordion({
    super.key,
    required this.rules,
    required this.index,
    required super.child,
  });

  // The accordion's lit headings, and where this one stands among them.
  final _RulesAside rules;
  final int index;

  static bool of(BuildContext context) => placeOf(context) != null;

  static _InAccordion? placeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InAccordion>();

  @override
  bool updateShouldNotify(_InAccordion old) =>
      rules != old.rules || index != old.index;
}

// Which of an accordion's headings are lit (under a pointer, the keyboard's
// focus or a press). A lit plate reaches past the keyline, while a rule runs
// only between the keylines: across the plate's edge it would print a
// two-toned edge, so the rules a lit heading meets stand aside, clear.
class _RulesAside extends ChangeNotifier {
  final _lit = <int>{};
  // Lit and shut: the heading meets the next one's rule as well.
  final _over = <int>{};
  bool _gone = false;

  void report(int index, {required bool lit, required bool shut}) {
    if (_gone) return;
    final a = lit ? _lit.add(index) : _lit.remove(index);
    final b = lit && shut ? _over.add(index) : _over.remove(index);
    if (a || b) notifyListeners();
  }

  // Whether the rule over the heading at [index] stands aside.
  bool hides(int index) => _lit.contains(index) || _over.contains(index - 1);

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }
}

class _AccordionColumn extends StatefulWidget {
  const _AccordionColumn({required this.children});

  final List<Widget> children;

  @override
  State<_AccordionColumn> createState() => _AccordionColumnState();
}

class _AccordionColumnState extends State<_AccordionColumn> {
  final _rules = _RulesAside();

  @override
  void dispose() {
    _rules.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, child) in widget.children.indexed)
        _InAccordion(
          key: child.key == null ? null : ValueKey<Key>(child.key!),
          rules: _rules,
          index: i,
          child: child,
        ),
    ],
  );
}

// A rule standing aside: clear, at its width, so nothing moves.
ComicStyle _ruleAside(ComicThemeData t) {
  final look = comicStyleOf([t.components.dividerStyle], const {});
  return ComicStyle(
    side: WidgetStatePropertyAll(
      BorderSide(
        color: const Color(0x00000000),
        width: look.side?.width ?? t.rule(2),
      ),
    ),
  );
}

/// Sections that open and close under their titles, such as questions with
/// their answers.
///
/// The accordion remembers what is open, from [initiallyExpanded] on. To keep
/// that yourself, set [expanded] and change it in [onExpansionChanged].
///
/// ```dart
/// ComicAccordion<String>(multiple: false, initiallyExpanded: const {'cast'}, children: const [ComicDisclosure(value: 'cast', title: Text('The cast'), child: Text('Six heroes and a cat.')), ComicDisclosure(value: 'run', title: Text('The run'), child: Text('Twelve issues, monthly.'))])
/// ```
class ComicAccordion<T> extends StatelessWidget {
  /// An accordion with [children].
  const ComicAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
  }) : assert(
         collapsible || !multiple,
         'every section of a multiple accordion can shut',
       );

  /// The disclosures, each with a value.
  final List<Widget> children;

  /// The values of the open sections; null keeps them inside, starting with
  /// [initiallyExpanded].
  final Set<T>? expanded;

  /// The values of the sections that are open at first, when [expanded] is
  /// null.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open sections when one opens or closes.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections can be open at once.
  final bool multiple;

  /// Whether the last open section can be closed. It can be false only when
  /// [multiple] is false.
  final bool collapsible;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _AccordionColumn(children: children),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const {},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'collapsible: false',
        ),
      );
  }
}

/// A table for a few facts.
///
/// In a space narrower than 600 each row becomes a small list.
///
/// ```dart
/// ComicTable(columns: [Text('Issue'), Text('Pages')], rows: [[Text('Twelve'), Text('24')], [Text('Thirteen'), Text('32')]])
/// ```
class ComicTable extends StatelessWidget {
  /// A table with [columns] and [rows].
  const ComicTable({
    super.key,
    this.style,
    required this.columns,
    required this.rows,
  });

  /// Its style, over [ComicComponentThemes.tableStyle].
  ///
  /// Uses only `foregroundColor`, `sideColor`, `side`, `padding` and
  /// `textStyle`.
  final ComicStyle? style;

  /// The headings of the columns.
  final List<Widget> columns;

  /// The rows. Each needs a cell for every column.
  final List<List<Widget>> rows;
  @override
  Widget build(BuildContext context) {
    assert(columns.isNotEmpty);
    assert(rows.every((row) => row.length == columns.length));
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.tableStyle], const {});
    final cellPad =
        look.padding(Directionality.of(context)) ??
        const EdgeInsets.all(ComicSpace.near);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows.length; i++)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : ComicSpace.near),
                  child: ComicPanel(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var j = 0; j < columns.length; j++)
                          ComicKvRow(columns[j], rows[i][j], isFirst: j == 0),
                      ],
                    ),
                  ),
                ),
            ],
          );
        }
        return Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          border: TableBorder(
            horizontalInside:
                look.side ??
                BorderSide(
                  color: look.sideColor ?? t.colors.divider,
                  width: t.rule(2),
                ),
          ),
          children: [
            TableRow(
              children: [
                for (final column in columns)
                  Padding(
                    padding: cellPad,
                    child: Semantics(
                      header: true,
                      child: comicText(
                        column,
                        comicTextStyle(t.type.title, look),
                      ),
                    ),
                  ),
              ],
            ),
            for (final row in rows)
              TableRow(
                children: [
                  for (final cell in row)
                    Padding(
                      padding: cellPad,
                      child: comicText(cell, comicTextStyle(t.type.body, look)),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<Widget>('columns', columns))
      ..add(IterableProperty<List<Widget>>('rows', rows));
  }
}
